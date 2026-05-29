import 'package:timezone/timezone.dart' as tz;
import 'contact_model.dart';

class ContactService {
  static final ContactService _instance = ContactService._internal();
  factory ContactService() => _instance;
  ContactService._internal();

  /// Safely get timezone location, returns UTC if not found
  tz.Location _safeGetLocation(String timeZone) {
    try {
      return tz.getLocation(timeZone);
    } catch (e) {
      // Fallback to UTC if timezone not found
      return tz.UTC;
    }
  }

  /// Check if a contact is currently available
  ContactAvailability checkAvailability(TimeZoneContact contact) {
    final now = DateTime.now().toUtc();
    final location = _safeGetLocation(contact.timeZone);
    final localTime = tz.TZDateTime.from(now, location);
    
    final hour = localTime.hour;
    final dayOfWeek = localTime.weekday;
    
    final isWeekend = !contact.workDays.contains(dayOfWeek);
    final isBusinessHours = hour >= contact.workStartHour && hour < contact.workEndHour;
    
    bool isAvailable;
    String status;
    String statusMessage;
    DateTime? nextAvailableTime;

    if (contact.availabilityPreference == ContactAvailabilityPreference.anytime) {
      // Available anytime except late night (11 PM - 6 AM)
      isAvailable = hour >= 6 && hour < 23;
      status = isAvailable ? 'available' : 'sleeping';
      statusMessage = isAvailable 
          ? 'Available to contact'
          : 'Likely sleeping - wait until morning';
    } else {
      // Business hours preference
      if (isWeekend) {
        isAvailable = false;
        status = 'weekend';
        statusMessage = 'It\'s their weekend';
        nextAvailableTime = _getNextWorkday(localTime, contact);
      } else if (isBusinessHours) {
        isAvailable = true;
        status = 'working';
        statusMessage = 'Currently in work hours';
      } else if (hour < contact.workStartHour) {
        isAvailable = false;
        status = 'before_work';
        statusMessage = 'Work starts at ${contact.workStartHour}:00';
        nextAvailableTime = DateTime(
          localTime.year, localTime.month, localTime.day,
          contact.workStartHour,
        );
      } else {
        isAvailable = false;
        status = 'after_work';
        statusMessage = 'Work ended at ${contact.workEndHour}:00';
        nextAvailableTime = _getNextWorkday(localTime, contact);
      }
    }

    return ContactAvailability(
      contact: contact,
      localTime: localTime,
      isAvailable: isAvailable,
      isBusinessHours: isBusinessHours,
      isWeekend: isWeekend,
      status: status,
      statusMessage: statusMessage,
      nextAvailableTime: nextAvailableTime,
    );
  }

  DateTime _getNextWorkday(DateTime current, TimeZoneContact contact) {
    var next = current.add(const Duration(days: 1));
    while (!contact.workDays.contains(next.weekday)) {
      next = next.add(const Duration(days: 1));
    }
    return DateTime(next.year, next.month, next.day, contact.workStartHour);
  }

  /// Get the best time to call a contact today
  DateTime? getBestTimeToCallToday(TimeZoneContact contact) {
    final now = DateTime.now().toUtc();
    final location = _safeGetLocation(contact.timeZone);
    final localTime = tz.TZDateTime.from(now, location);
    
    // If it's a weekend, no good time today
    if (!contact.workDays.contains(localTime.weekday)) {
      return null;
    }
    
    // If before work hours, return work start time
    if (localTime.hour < contact.workStartHour) {
      return DateTime(
        localTime.year, localTime.month, localTime.day,
        contact.workStartHour,
      );
    }
    
    // If during work hours, return now
    if (localTime.hour < contact.workEndHour) {
      return localTime;
    }
    
    // After work hours, no good time today
    return null;
  }

  /// Find optimal meeting time for multiple contacts
  List<DateTime> findOptimalMeetingTimes({
    required List<TimeZoneContact> contacts,
    required int durationMinutes,
    int daysToCheck = 7,
  }) {
    final optimalTimes = <DateTime>[];
    final now = DateTime.now();

    for (int day = 0; day < daysToCheck; day++) {
      final checkDate = now.add(Duration(days: day));
      
      // Check each hour of the day
      for (int hour = 0; hour < 24; hour++) {
        final proposedTime = DateTime(
          checkDate.year, checkDate.month, checkDate.day, hour,
        );
        
        if (_isGoodTimeForAll(contacts, proposedTime)) {
          optimalTimes.add(proposedTime);
        }
      }
    }

    return optimalTimes;
  }

  bool _isGoodTimeForAll(List<TimeZoneContact> contacts, DateTime utcTime) {
    for (final contact in contacts) {
      final location = _safeGetLocation(contact.timeZone);
      final localTime = tz.TZDateTime.from(utcTime, location);
      
      // Check if it's a workday
      if (!contact.workDays.contains(localTime.weekday)) {
        return false;
      }
      
      // Check if it's during work hours
      if (localTime.hour < contact.workStartHour || 
          localTime.hour >= contact.workEndHour) {
        return false;
      }
    }
    return true;
  }

  /// Get formatted local time for a contact
  String getFormattedLocalTime(TimeZoneContact contact) {
    final now = DateTime.now().toUtc();
    final location = _safeGetLocation(contact.timeZone);
    final localTime = tz.TZDateTime.from(now, location);
    
    return '${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}';
  }

  /// Get time difference from local time
  String getTimeDifference(TimeZoneContact contact) {
    final now = DateTime.now();
    final location = _safeGetLocation(contact.timeZone);
    final contactTime = tz.TZDateTime.from(now.toUtc(), location);
    
    final diff = contactTime.timeZoneOffset.inHours - now.timeZoneOffset.inHours;
    
    if (diff == 0) return 'Same time';
    if (diff > 0) return '+$diff hours';
    return '$diff hours';
  }

  /// Get display name for timezone
  String getTimeZoneDisplayName(String timeZone) {
    final parts = timeZone.split('/');
    if (parts.length > 1) {
      return parts.last.replaceAll('_', ' ');
    }
    return timeZone;
  }

  /// Popular time zones for quick selection
  List<Map<String, String>> getPopularTimeZones() {
    return [
      {'zone': 'America/New_York', 'city': 'New York', 'country': 'USA'},
      {'zone': 'America/Los_Angeles', 'city': 'Los Angeles', 'country': 'USA'},
      {'zone': 'America/Chicago', 'city': 'Chicago', 'country': 'USA'},
      {'zone': 'Europe/London', 'city': 'London', 'country': 'UK'},
      {'zone': 'Europe/Paris', 'city': 'Paris', 'country': 'France'},
      {'zone': 'Europe/Berlin', 'city': 'Berlin', 'country': 'Germany'},
      {'zone': 'Asia/Tokyo', 'city': 'Tokyo', 'country': 'Japan'},
      {'zone': 'Asia/Shanghai', 'city': 'Shanghai', 'country': 'China'},
      {'zone': 'Asia/Singapore', 'city': 'Singapore', 'country': 'Singapore'},
      {'zone': 'Asia/Dubai', 'city': 'Dubai', 'country': 'UAE'},
      {'zone': 'Asia/Mumbai', 'city': 'Mumbai', 'country': 'India'},
      {'zone': 'Australia/Sydney', 'city': 'Sydney', 'country': 'Australia'},
      {'zone': 'Pacific/Auckland', 'city': 'Auckland', 'country': 'New Zealand'},
      {'zone': 'America/Sao_Paulo', 'city': 'São Paulo', 'country': 'Brazil'},
      {'zone': 'Africa/Lagos', 'city': 'Lagos', 'country': 'Nigeria'},
    ];
  }
}
