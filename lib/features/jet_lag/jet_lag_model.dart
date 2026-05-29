import 'package:hive/hive.dart';

part 'jet_lag_model.g.dart';

@HiveType(typeId: 3)
class Trip extends HiveObject {
  @HiveField(0)
  String id = DateTime.now().millisecondsSinceEpoch.toString();
  
  @HiveField(1)
  late String name;
  
  @HiveField(2)
  late String fromTimeZone;
  
  @HiveField(3)
  late String toTimeZone;
  
  @HiveField(4)
  late DateTime departureDate;
  
  @HiveField(5)
  DateTime? returnDate;
  
  // Trip details
  @HiveField(6)
  String? flightNumber;
  
  @HiveField(7)
  String? notes;
  
  @HiveField(8)
  bool isRoundTrip = false;
  
  // Jet lag preparation
  @HiveField(9)
  bool hasStartedPreparation = false;
  
  @HiveField(10)
  DateTime? preparationStartDate;
  
  @HiveField(11)
  DateTime createdAt = DateTime.now();
  
  @HiveField(12)
  DateTime updatedAt = DateTime.now();
}

class JetLagTip {
  final String id;
  final String title;
  final String description;
  final String category; // 'sleep', 'light', 'food', 'exercise', 'general'
  final int daysBeforeDeparture;
  final TimeOfDay? recommendedTime;
  final JetLagTipPriority priority;
  final String? actionText;
  final bool isCompleted;

  JetLagTip({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.daysBeforeDeparture,
    this.recommendedTime,
    required this.priority,
    this.actionText,
    this.isCompleted = false,
  });

  JetLagTip copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    int? daysBeforeDeparture,
    TimeOfDay? recommendedTime,
    JetLagTipPriority? priority,
    String? actionText,
    bool? isCompleted,
  }) {
    return JetLagTip(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      daysBeforeDeparture: daysBeforeDeparture ?? this.daysBeforeDeparture,
      recommendedTime: recommendedTime ?? this.recommendedTime,
      priority: priority ?? this.priority,
      actionText: actionText ?? this.actionText,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

enum JetLagTipPriority {
  low,
  medium,
  high,
  critical,
}

extension JetLagTipPriorityExtension on JetLagTipPriority {
  String get displayName {
    switch (this) {
      case JetLagTipPriority.low:
        return 'Optional';
      case JetLagTipPriority.medium:
        return 'Recommended';
      case JetLagTipPriority.high:
        return 'Important';
      case JetLagTipPriority.critical:
        return 'Essential';
    }
  }

  int get colorValue {
    switch (this) {
      case JetLagTipPriority.low:
        return 0xFF9E9E9E; // Grey
      case JetLagTipPriority.medium:
        return 0xFF2196F3; // Blue
      case JetLagTipPriority.high:
        return 0xFFFF9800; // Orange
      case JetLagTipPriority.critical:
        return 0xFFF44336; // Red
    }
  }
}

class JetLagAnalysis {
  final int timeZoneDifference; // Hours difference
  final JetLagDirection direction;
  final JetLagSeverity severity;
  final int estimatedRecoveryDays;
  final List<JetLagTip> preparationTips;
  final List<JetLagTip> duringFlightTips;
  final List<JetLagTip> arrivalTips;
  final String summary;

  JetLagAnalysis({
    required this.timeZoneDifference,
    required this.direction,
    required this.severity,
    required this.estimatedRecoveryDays,
    required this.preparationTips,
    required this.duringFlightTips,
    required this.arrivalTips,
    required this.summary,
  });
}

enum JetLagDirection {
  eastward,
  westward,
  minimal,
}

extension JetLagDirectionExtension on JetLagDirection {
  String get displayName {
    switch (this) {
      case JetLagDirection.eastward:
        return 'Eastward Travel';
      case JetLagDirection.westward:
        return 'Westward Travel';
      case JetLagDirection.minimal:
        return 'Minimal Time Change';
    }
  }

  String get description {
    switch (this) {
      case JetLagDirection.eastward:
        return 'Generally more challenging - your body needs to advance its clock';
      case JetLagDirection.westward:
        return 'Usually easier - your body needs to delay its clock';
      case JetLagDirection.minimal:
        return 'Little to no jet lag expected';
    }
  }
}

enum JetLagSeverity {
  none,
  mild,
  moderate,
  severe,
}

extension JetLagSeverityExtension on JetLagSeverity {
  String get displayName {
    switch (this) {
      case JetLagSeverity.none:
        return 'No Jet Lag';
      case JetLagSeverity.mild:
        return 'Mild Jet Lag';
      case JetLagSeverity.moderate:
        return 'Moderate Jet Lag';
      case JetLagSeverity.severe:
        return 'Severe Jet Lag';
    }
  }

  int get colorValue {
    switch (this) {
      case JetLagSeverity.none:
        return 0xFF4CAF50; // Green
      case JetLagSeverity.mild:
        return 0xFF8BC34A; // Light Green
      case JetLagSeverity.moderate:
        return 0xFFFF9800; // Orange
      case JetLagSeverity.severe:
        return 0xFFF44336; // Red
    }
  }
}

class TimeOfDay {
  final int hour;
  final int minute;

  const TimeOfDay({required this.hour, required this.minute});

  String get formatted {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '${displayHour.toString()}:${minute.toString().padLeft(2, '0')} $period';
  }

  String get formatted24 {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
}