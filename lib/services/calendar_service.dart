import 'package:device_calendar/device_calendar.dart';
import 'package:timezone/timezone.dart' as tz;

class CalendarService {
  static final CalendarService _instance = CalendarService._internal();
  factory CalendarService() => _instance;
  CalendarService._internal();

  final DeviceCalendarPlugin _calendarPlugin = DeviceCalendarPlugin();
  bool _hasPermission = false;
  List<Calendar>? _calendars;

  bool get hasPermission => _hasPermission;
  List<Calendar>? get calendars => _calendars;

  /// Initialize and request calendar permissions
  Future<bool> initialize() async {
    try {
      var permissionsGranted = await _calendarPlugin.hasPermissions();
      if (permissionsGranted.isSuccess && (permissionsGranted.data == null || !permissionsGranted.data!)) {
        permissionsGranted = await _calendarPlugin.requestPermissions();
      }
      
      _hasPermission = permissionsGranted.isSuccess && permissionsGranted.data == true;
      
      if (_hasPermission) {
        await _loadCalendars();
      }
      
      return _hasPermission;
    } catch (e) {
      print('Calendar initialization error: $e');
      return false;
    }
  }

  /// Load available calendars
  Future<void> _loadCalendars() async {
    try {
      final calendarsResult = await _calendarPlugin.retrieveCalendars();
      if (calendarsResult.isSuccess) {
        _calendars = calendarsResult.data;
      }
    } catch (e) {
      print('Error loading calendars: $e');
    }
  }

  /// Get events from all calendars within a date range
  Future<List<CalendarEvent>> getEvents({
    required DateTime startDate,
    required DateTime endDate,
    List<String>? calendarIds,
  }) async {
    if (!_hasPermission || _calendars == null) {
      return [];
    }

    final allEvents = <CalendarEvent>[];
    final calendarsToCheck = calendarIds != null
        ? _calendars!.where((c) => calendarIds.contains(c.id)).toList()
        : _calendars!;

    for (final calendar in calendarsToCheck) {
      if (calendar.id == null) continue;
      
      try {
        final eventsResult = await _calendarPlugin.retrieveEvents(
          calendar.id!,
          RetrieveEventsParams(
            startDate: startDate,
            endDate: endDate,
          ),
        );
        
        if (eventsResult.isSuccess && eventsResult.data != null) {
          for (final event in eventsResult.data!) {
            allEvents.add(CalendarEvent(
              id: event.eventId ?? '',
              calendarId: calendar.id!,
              title: event.title ?? 'Untitled',
              description: event.description,
              startTime: event.start ?? DateTime.now(),
              endTime: event.end ?? DateTime.now(),
              location: event.location,
              isAllDay: event.allDay ?? false,
              attendees: event.attendees?.map((a) => EventAttendee(
                name: a?.name ?? '',
                email: a?.emailAddress ?? '',
                isOrganizer: a?.isOrganiser ?? false,
              )).toList() ?? [],
            ));
          }
        }
      } catch (e) {
        print('Error retrieving events from calendar ${calendar.name}: $e');
      }
    }

    // Sort by start time
    allEvents.sort((a, b) => a.startTime.compareTo(b.startTime));
    return allEvents;
  }

  /// Create a new calendar event
  Future<String?> createEvent({
    required String calendarId,
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    String? description,
    String? location,
    List<String>? attendeeEmails,
    int? reminderMinutes,
  }) async {
    if (!_hasPermission) return null;

    try {
      final event = Event(calendarId);
      event.title = title;
      event.start = tz.TZDateTime.from(startTime, tz.local);
      event.end = tz.TZDateTime.from(endTime, tz.local);
      event.description = description;
      event.location = location;
      
      if (attendeeEmails != null) {
        event.attendees = attendeeEmails.map((email) => Attendee(
          emailAddress: email,
          name: email.split('@').first,
        )).toList();
      }
      
      if (reminderMinutes != null) {
        event.reminders = [Reminder(minutes: reminderMinutes)];
      }

      final result = await _calendarPlugin.createOrUpdateEvent(event);
      return result?.data;
    } catch (e) {
      print('Error creating event: $e');
      return null;
    }
  }

  /// Delete a calendar event
  Future<bool> deleteEvent(String calendarId, String eventId) async {
    if (!_hasPermission) return false;

    try {
      final result = await _calendarPlugin.deleteEvent(calendarId, eventId);
      return result.isSuccess;
    } catch (e) {
      print('Error deleting event: $e');
      return false;
    }
  }

  /// Get today's events
  Future<List<CalendarEvent>> getTodayEvents() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    
    return getEvents(startDate: startOfDay, endDate: endOfDay);
  }

  /// Get upcoming events for the next N days
  Future<List<CalendarEvent>> getUpcomingEvents({int days = 7}) async {
    final now = DateTime.now();
    final endDate = now.add(Duration(days: days));
    
    return getEvents(startDate: now, endDate: endDate);
  }

  /// Find free time slots between events
  List<TimeSlot> findFreeSlots({
    required List<CalendarEvent> events,
    required DateTime startDate,
    required DateTime endDate,
    required int workStartHour,
    required int workEndHour,
    required int minDurationMinutes,
  }) {
    final freeSlots = <TimeSlot>[];
    var currentDate = startDate;

    while (currentDate.isBefore(endDate)) {
      // Skip weekends
      if (currentDate.weekday <= 5) {
        final dayStart = DateTime(
          currentDate.year, currentDate.month, currentDate.day, workStartHour,
        );
        final dayEnd = DateTime(
          currentDate.year, currentDate.month, currentDate.day, workEndHour,
        );

        // Get events for this day
        final dayEvents = events.where((e) =>
          e.startTime.year == currentDate.year &&
          e.startTime.month == currentDate.month &&
          e.startTime.day == currentDate.day
        ).toList();

        // Find gaps between events
        var slotStart = dayStart;
        for (final event in dayEvents) {
          if (event.startTime.isAfter(slotStart)) {
            final duration = event.startTime.difference(slotStart).inMinutes;
            if (duration >= minDurationMinutes) {
              freeSlots.add(TimeSlot(
                start: slotStart,
                end: event.startTime,
                durationMinutes: duration,
              ));
            }
          }
          if (event.endTime.isAfter(slotStart)) {
            slotStart = event.endTime;
          }
        }

        // Check for free time after last event
        if (slotStart.isBefore(dayEnd)) {
          final duration = dayEnd.difference(slotStart).inMinutes;
          if (duration >= minDurationMinutes) {
            freeSlots.add(TimeSlot(
              start: slotStart,
              end: dayEnd,
              durationMinutes: duration,
            ));
          }
        }
      }

      currentDate = currentDate.add(const Duration(days: 1));
    }

    return freeSlots;
  }

  /// Get default calendar for creating events
  Calendar? getDefaultCalendar() {
    if (_calendars == null || _calendars!.isEmpty) return null;
    
    // Try to find a primary/default calendar
    return _calendars!.firstWhere(
      (c) => c.isDefault == true,
      orElse: () => _calendars!.first,
    );
  }
}

class CalendarEvent {
  final String id;
  final String calendarId;
  final String title;
  final String? description;
  final DateTime startTime;
  final DateTime endTime;
  final String? location;
  final bool isAllDay;
  final List<EventAttendee> attendees;

  CalendarEvent({
    required this.id,
    required this.calendarId,
    required this.title,
    this.description,
    required this.startTime,
    required this.endTime,
    this.location,
    required this.isAllDay,
    required this.attendees,
  });

  int get durationMinutes => endTime.difference(startTime).inMinutes;
  
  String get formattedTimeRange {
    final startStr = '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
    final endStr = '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';
    return '$startStr - $endStr';
  }
}

class EventAttendee {
  final String name;
  final String email;
  final bool isOrganizer;

  EventAttendee({
    required this.name,
    required this.email,
    required this.isOrganizer,
  });
}

class TimeSlot {
  final DateTime start;
  final DateTime end;
  final int durationMinutes;

  TimeSlot({
    required this.start,
    required this.end,
    required this.durationMinutes,
  });
}
