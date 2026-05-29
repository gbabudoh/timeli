import 'dart:math';
import 'golden_window_model.dart';

class GoldenWindowService {
  static final GoldenWindowService _instance = GoldenWindowService._internal();
  factory GoldenWindowService() => _instance;
  GoldenWindowService._internal();

  /// Find the optimal meeting times for given time zones
  Future<GoldenWindowResult> findGoldenWindow({
    required List<String> timeZones,
    required MeetingType meetingType,
    int startHour = 9,
    int endHour = 17,
    List<String> preferredDays = const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'],
    DateTime? startDate,
  }) async {
    final searchStartDate = startDate ?? DateTime.now();
    final slots = <TimeSlot>[];
    final alternativesByDay = <String, List<TimeSlot>>{};

    // Search for the next 7 days
    for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
      final searchDate = searchStartDate.add(Duration(days: dayOffset));
      final dayName = _getDayName(searchDate.weekday);
      
      // Skip if not a preferred day
      if (!preferredDays.contains(dayName)) continue;

      final daySlots = await _findSlotsForDay(
        timeZones: timeZones,
        date: searchDate,
        startHour: startHour,
        endHour: endHour,
        duration: meetingType.duration,
      );

      slots.addAll(daySlots);
      if (daySlots.isNotEmpty) {
        alternativesByDay[dayName] = daySlots;
      }
    }

    // Sort slots by score (best first)
    slots.sort((a, b) => b.score.compareTo(a.score));

    // Get top recommendations
    final recommendedSlots = slots.take(5).toList();
    final bestSlot = slots.isNotEmpty ? slots.first : null;

    final summary = _generateSummary(slots, timeZones.length);

    return GoldenWindowResult(
      recommendedSlots: recommendedSlots,
      bestSlot: bestSlot,
      alternativesByDay: alternativesByDay,
      summary: summary,
    );
  }

  /// Find available time slots for a specific day
  Future<List<TimeSlot>> _findSlotsForDay({
    required List<String> timeZones,
    required DateTime date,
    required int startHour,
    required int endHour,
    required int duration,
  }) async {
    final slots = <TimeSlot>[];
    
    // Check every 30-minute interval
    for (int hour = startHour; hour < endHour; hour++) {
      for (int minute = 0; minute < 60; minute += 30) {
        final slotStart = DateTime(date.year, date.month, date.day, hour, minute);
        final slotEnd = slotStart.add(Duration(minutes: duration));
        
        // Don't go past end hour
        if (slotEnd.hour >= endHour && slotEnd.minute > 0) continue;

        final participants = <ParticipantAvailability>[];
        double totalScore = 0;

        // Evaluate each time zone
        for (final timeZone in timeZones) {
          final participant = _evaluateParticipant(timeZone, slotStart);
          participants.add(participant);
          totalScore += _getParticipantScore(participant);
        }

        final averageScore = totalScore / timeZones.length;
        final reason = _generateSlotReason(participants, averageScore);

        // Only include slots with reasonable scores
        if (averageScore >= 30) {
          slots.add(TimeSlot(
            startTime: slotStart,
            endTime: slotEnd,
            participants: participants,
            score: averageScore,
            reason: reason,
          ));
        }
      }
    }

    return slots;
  }

  /// Evaluate a participant's availability for a given time
  ParticipantAvailability _evaluateParticipant(String timeZone, DateTime utcTime) {
    // For demo purposes, we'll simulate time zone conversion
    // In a real app, you'd use the timezone package properly
    final localTime = _convertToTimeZone(utcTime, timeZone);
    final cityName = _getCityFromTimeZone(timeZone);
    
    final hour = localTime.hour;
    final isWeekend = localTime.weekday >= 6;
    final isBusinessHours = !isWeekend && hour >= 9 && hour < 17;
    
    String status;
    String statusReason;

    if (isWeekend) {
      status = 'poor';
      statusReason = 'Weekend';
    } else if (hour >= 9 && hour < 12) {
      status = 'excellent';
      statusReason = 'Prime morning hours';
    } else if (hour >= 12 && hour < 14) {
      status = 'good';
      statusReason = 'Lunch time';
    } else if (hour >= 14 && hour < 17) {
      status = 'excellent';
      statusReason = 'Prime afternoon hours';
    } else if (hour >= 8 && hour < 9) {
      status = 'good';
      statusReason = 'Early morning';
    } else if (hour >= 17 && hour < 19) {
      status = 'acceptable';
      statusReason = 'After hours';
    } else {
      status = 'poor';
      statusReason = 'Outside business hours';
    }

    return ParticipantAvailability(
      timeZone: timeZone,
      cityName: cityName,
      localTime: localTime,
      isBusinessHours: isBusinessHours,
      isWeekend: isWeekend,
      status: status,
      statusReason: statusReason,
    );
  }

  /// Convert UTC time to a specific time zone (simplified)
  DateTime _convertToTimeZone(DateTime utcTime, String timeZone) {
    // Simplified time zone conversion for demo
    // In production, use the timezone package
    final offsets = {
      'America/New_York': -5,
      'America/Los_Angeles': -8,
      'Europe/London': 0,
      'Europe/Paris': 1,
      'Asia/Tokyo': 9,
      'Asia/Shanghai': 8,
      'Australia/Sydney': 11,
      'America/Chicago': -6,
      'America/Denver': -7,
      'Asia/Mumbai': 5.5,
    };

    final offset = offsets[timeZone] ?? 0;
    return utcTime.add(Duration(hours: offset.floor(), minutes: ((offset % 1) * 60).round()));
  }

  /// Get city name from time zone
  String _getCityFromTimeZone(String timeZone) {
    final parts = timeZone.split('/');
    if (parts.length > 1) {
      return parts.last.replaceAll('_', ' ');
    }
    return timeZone;
  }

  /// Get numeric score for a participant
  double _getParticipantScore(ParticipantAvailability participant) {
    switch (participant.status) {
      case 'excellent':
        return 100;
      case 'good':
        return 75;
      case 'acceptable':
        return 50;
      case 'poor':
        return 25;
      default:
        return 0;
    }
  }

  /// Generate reason for a time slot
  String _generateSlotReason(List<ParticipantAvailability> participants, double score) {
    final excellentCount = participants.where((p) => p.status == 'excellent').length;
    final goodCount = participants.where((p) => p.status == 'good').length;
    final total = participants.length;

    if (score >= 90) {
      return 'Perfect time for everyone';
    } else if (score >= 75) {
      return 'Great time for most participants';
    } else if (score >= 60) {
      return 'Good compromise for all time zones';
    } else if (score >= 40) {
      return 'Acceptable but not ideal';
    } else {
      return 'Challenging time for some participants';
    }
  }

  /// Generate summary of results
  String _generateSummary(List<TimeSlot> slots, int participantCount) {
    if (slots.isEmpty) {
      return 'No suitable meeting times found. Consider adjusting your preferences or meeting duration.';
    }

    final bestScore = slots.first.score;
    final goodSlots = slots.where((s) => s.score >= 75).length;

    if (bestScore >= 90) {
      return 'Excellent! Found ${slots.length} great meeting times with $goodSlots premium options.';
    } else if (bestScore >= 75) {
      return 'Good options available! Found ${slots.length} suitable times with $goodSlots strong candidates.';
    } else if (bestScore >= 50) {
      return 'Some compromises needed. Found ${slots.length} workable times across $participantCount time zones.';
    } else {
      return 'Limited options due to time zone constraints. Consider flexible scheduling or shorter meetings.';
    }
  }

  /// Get day name from weekday number
  String _getDayName(int weekday) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[weekday - 1];
  }

  /// Get sample time zones for demo
  List<String> getSampleTimeZones() {
    return [
      'America/New_York',
      'Europe/London',
      'Asia/Tokyo',
      'America/Los_Angeles',
      'Europe/Paris',
      'Asia/Shanghai',
      'Australia/Sydney',
      'America/Chicago',
      'Asia/Mumbai',
    ];
  }

  /// Get display name for time zone
  String getTimeZoneDisplayName(String timeZone) {
    final cityName = _getCityFromTimeZone(timeZone);
    final offset = _getTimeZoneOffset(timeZone);
    
    return '$cityName (UTC$offset)';
  }

  /// Get time zone offset
  String _getTimeZoneOffset(String timeZone) {
    final offsets = {
      'America/New_York': '-5',
      'America/Los_Angeles': '-8',
      'Europe/London': '0',
      'Europe/Paris': '+1',
      'Asia/Tokyo': '+9',
      'Asia/Shanghai': '+8',
      'Australia/Sydney': '+11',
      'America/Chicago': '-6',
      'America/Denver': '-7',
      'Asia/Mumbai': '+5:30',
    };

    return offsets[timeZone] ?? '0';
  }
}