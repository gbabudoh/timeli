import 'package:hive/hive.dart';

part 'golden_window_model.g.dart';

@HiveType(typeId: 2)
class SchedulingGroup extends HiveObject {
  @HiveField(0)
  String id = DateTime.now().millisecondsSinceEpoch.toString();
  
  @HiveField(1)
  late String name;
  
  @HiveField(2)
  late List<String> timeZones;
  
  // Meeting preferences
  @HiveField(3)
  int startHour = 9; // 9 AM
  
  @HiveField(4)
  int endHour = 17; // 5 PM
  
  @HiveField(5)
  List<String> preferredDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
  
  @HiveField(6)
  int meetingDuration = 60; // minutes
  
  @HiveField(7)
  DateTime createdAt = DateTime.now();
  
  @HiveField(8)
  DateTime updatedAt = DateTime.now();
}

class TimeSlot {
  final DateTime startTime;
  final DateTime endTime;
  final List<ParticipantAvailability> participants;
  final double score; // 0-100, higher is better
  final String reason;

  TimeSlot({
    required this.startTime,
    required this.endTime,
    required this.participants,
    required this.score,
    required this.reason,
  });

  String get formattedTimeRange {
    final start = '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
    final end = '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';
    return '$start - $end';
  }

  String get dayOfWeek {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[startTime.weekday - 1];
  }
}

class ParticipantAvailability {
  final String timeZone;
  final String cityName;
  final DateTime localTime;
  final bool isBusinessHours;
  final bool isWeekend;
  final String status; // 'excellent', 'good', 'acceptable', 'poor'
  final String statusReason;

  ParticipantAvailability({
    required this.timeZone,
    required this.cityName,
    required this.localTime,
    required this.isBusinessHours,
    required this.isWeekend,
    required this.status,
    required this.statusReason,
  });

  String get formattedLocalTime {
    return '${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}';
  }
}

class GoldenWindowResult {
  final List<TimeSlot> recommendedSlots;
  final TimeSlot? bestSlot;
  final Map<String, List<TimeSlot>> alternativesByDay;
  final String summary;

  GoldenWindowResult({
    required this.recommendedSlots,
    this.bestSlot,
    required this.alternativesByDay,
    required this.summary,
  });
}

enum MeetingType {
  quick, // 15-30 minutes
  standard, // 60 minutes
  extended, // 90-120 minutes
  workshop, // 2-4 hours
}

extension MeetingTypeExtension on MeetingType {
  int get duration {
    switch (this) {
      case MeetingType.quick:
        return 30;
      case MeetingType.standard:
        return 60;
      case MeetingType.extended:
        return 90;
      case MeetingType.workshop:
        return 180;
    }
  }

  String get displayName {
    switch (this) {
      case MeetingType.quick:
        return 'Quick Meeting';
      case MeetingType.standard:
        return 'Standard Meeting';
      case MeetingType.extended:
        return 'Extended Meeting';
      case MeetingType.workshop:
        return 'Workshop';
    }
  }
}