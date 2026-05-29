import 'package:timezone/timezone.dart' as tz;

class WellnessService {
  static final WellnessService _instance = WellnessService._internal();
  factory WellnessService() => _instance;
  WellnessService._internal();

  /// Calculate circadian rhythm phase based on home timezone
  CircadianPhase getCircadianPhase({
    required String homeTimeZone,
    required String currentTimeZone,
  }) {
    final now = DateTime.now().toUtc();
    
    // Get body clock time (based on home timezone)
    final homeLocation = tz.getLocation(homeTimeZone);
    final bodyTime = tz.TZDateTime.from(now, homeLocation);
    
    // Get local time
    final localLocation = tz.getLocation(currentTimeZone);
    final localTime = tz.TZDateTime.from(now, localLocation);
    
    final bodyHour = bodyTime.hour;
    final localHour = localTime.hour;
    final hourDiff = localHour - bodyHour;
    
    // Determine circadian phase based on body clock
    CircadianState bodyState;
    String recommendation;
    
    if (bodyHour >= 6 && bodyHour < 9) {
      bodyState = CircadianState.waking;
      recommendation = 'Your body is waking up. Get bright light exposure.';
    } else if (bodyHour >= 9 && bodyHour < 12) {
      bodyState = CircadianState.peakAlertness;
      recommendation = 'Peak alertness time. Great for focused work.';
    } else if (bodyHour >= 12 && bodyHour < 14) {
      bodyState = CircadianState.postLunchDip;
      recommendation = 'Natural energy dip. Light activity or short nap helps.';
    } else if (bodyHour >= 14 && bodyHour < 17) {
      bodyState = CircadianState.afternoonPeak;
      recommendation = 'Good coordination and reaction time.';
    } else if (bodyHour >= 17 && bodyHour < 19) {
      bodyState = CircadianState.physicalPeak;
      recommendation = 'Best time for exercise and physical activity.';
    } else if (bodyHour >= 19 && bodyHour < 21) {
      bodyState = CircadianState.windingDown;
      recommendation = 'Body temperature drops. Start relaxing.';
    } else if (bodyHour >= 21 && bodyHour < 23) {
      bodyState = CircadianState.melatoninRising;
      recommendation = 'Melatonin rising. Avoid bright screens.';
    } else {
      bodyState = CircadianState.sleeping;
      recommendation = 'Your body expects sleep. Rest if possible.';
    }
    
    return CircadianPhase(
      bodyClockTime: bodyTime,
      localTime: localTime,
      bodyState: bodyState,
      hourDifference: hourDiff,
      recommendation: recommendation,
      isAligned: hourDiff.abs() <= 2,
    );
  }

  /// Get personalized jet lag recovery plan
  JetLagRecoveryPlan createRecoveryPlan({
    required String fromTimeZone,
    required String toTimeZone,
    required DateTime arrivalDate,
    required TravelDirection direction,
  }) {
    final fromLocation = tz.getLocation(fromTimeZone);
    final toLocation = tz.getLocation(toTimeZone);
    
    final now = DateTime.now().toUtc();
    final fromOffset = tz.TZDateTime.from(now, fromLocation).timeZoneOffset;
    final toOffset = tz.TZDateTime.from(now, toLocation).timeZoneOffset;
    
    final hoursDiff = (toOffset.inHours - fromOffset.inHours).abs();
    final isEastward = toOffset.inHours > fromOffset.inHours;
    
    // Calculate recovery days (roughly 1 day per hour of time difference)
    final recoveryDays = (hoursDiff * 0.75).ceil();
    
    final tips = <WellnessTip>[];
    
    // Pre-departure tips
    tips.addAll(_getPreDepartureTips(hoursDiff, isEastward, arrivalDate));
    
    // During flight tips
    tips.addAll(_getDuringFlightTips(hoursDiff, isEastward));
    
    // Post-arrival tips
    tips.addAll(_getPostArrivalTips(hoursDiff, isEastward, arrivalDate, recoveryDays));
    
    return JetLagRecoveryPlan(
      fromTimeZone: fromTimeZone,
      toTimeZone: toTimeZone,
      hoursDifference: hoursDiff,
      isEastward: isEastward,
      estimatedRecoveryDays: recoveryDays,
      tips: tips,
      lightExposureSchedule: _createLightSchedule(isEastward, arrivalDate, recoveryDays),
      mealSchedule: _createMealSchedule(isEastward, arrivalDate, recoveryDays),
      sleepSchedule: _createSleepSchedule(isEastward, arrivalDate, recoveryDays),
    );
  }

  List<WellnessTip> _getPreDepartureTips(int hoursDiff, bool isEastward, DateTime arrival) {
    final tips = <WellnessTip>[];
    final daysBeforeStart = hoursDiff > 6 ? 5 : 3;
    
    for (int i = daysBeforeStart; i > 0; i--) {
      final tipDate = arrival.subtract(Duration(days: i));
      
      if (isEastward) {
        tips.add(WellnessTip(
          id: 'pre_sleep_$i',
          category: WellnessCategory.sleep,
          title: 'Shift sleep earlier',
          description: 'Go to bed ${30 * (daysBeforeStart - i + 1)} minutes earlier than usual.',
          scheduledTime: tipDate,
          priority: i <= 2 ? TipPriority.high : TipPriority.medium,
        ));
      } else {
        tips.add(WellnessTip(
          id: 'pre_sleep_$i',
          category: WellnessCategory.sleep,
          title: 'Shift sleep later',
          description: 'Go to bed ${30 * (daysBeforeStart - i + 1)} minutes later than usual.',
          scheduledTime: tipDate,
          priority: i <= 2 ? TipPriority.high : TipPriority.medium,
        ));
      }
    }
    
    return tips;
  }

  List<WellnessTip> _getDuringFlightTips(int hoursDiff, bool isEastward) {
    return [
      WellnessTip(
        id: 'flight_hydrate',
        category: WellnessCategory.hydration,
        title: 'Stay hydrated',
        description: 'Drink water every hour. Avoid alcohol and caffeine.',
        priority: TipPriority.critical,
      ),
      WellnessTip(
        id: 'flight_move',
        category: WellnessCategory.exercise,
        title: 'Move regularly',
        description: 'Walk the aisle every 2 hours. Do seated stretches.',
        priority: TipPriority.high,
      ),
      WellnessTip(
        id: 'flight_watch',
        category: WellnessCategory.general,
        title: 'Set watch to destination',
        description: 'Mentally adjust to the new time zone during the flight.',
        priority: TipPriority.medium,
      ),
      if (hoursDiff > 4)
        WellnessTip(
          id: 'flight_sleep',
          category: WellnessCategory.sleep,
          title: isEastward ? 'Try to sleep' : 'Stay awake if possible',
          description: isEastward 
              ? 'Sleep during the flight to arrive refreshed.'
              : 'Stay awake to help adjust to the later time zone.',
          priority: TipPriority.high,
        ),
    ];
  }

  List<WellnessTip> _getPostArrivalTips(int hoursDiff, bool isEastward, DateTime arrival, int recoveryDays) {
    final tips = <WellnessTip>[];
    
    // Day of arrival
    tips.add(WellnessTip(
      id: 'arrival_light',
      category: WellnessCategory.light,
      title: isEastward ? 'Get morning light' : 'Get evening light',
      description: isEastward
          ? 'Expose yourself to bright light in the morning to advance your clock.'
          : 'Get light exposure in the late afternoon/evening.',
      scheduledTime: arrival,
      priority: TipPriority.critical,
    ));
    
    tips.add(WellnessTip(
      id: 'arrival_caffeine',
      category: WellnessCategory.nutrition,
      title: 'Strategic caffeine use',
      description: 'Use caffeine only in the morning. Avoid after 2 PM local time.',
      scheduledTime: arrival,
      priority: TipPriority.high,
    ));
    
    // Recovery days
    for (int i = 1; i <= recoveryDays; i++) {
      final tipDate = arrival.add(Duration(days: i));
      
      tips.add(WellnessTip(
        id: 'recovery_sleep_$i',
        category: WellnessCategory.sleep,
        title: 'Maintain local sleep schedule',
        description: 'Go to bed and wake up at local times, even if tired.',
        scheduledTime: tipDate,
        priority: i <= 2 ? TipPriority.critical : TipPriority.high,
      ));
      
      tips.add(WellnessTip(
        id: 'recovery_meals_$i',
        category: WellnessCategory.nutrition,
        title: 'Eat at local meal times',
        description: 'Meals help reset your body clock. Eat breakfast, lunch, dinner at local times.',
        scheduledTime: tipDate,
        priority: TipPriority.high,
      ));
    }
    
    return tips;
  }

  List<ScheduleItem> _createLightSchedule(bool isEastward, DateTime arrival, int days) {
    final schedule = <ScheduleItem>[];
    
    for (int i = 0; i <= days; i++) {
      final date = arrival.add(Duration(days: i));
      
      if (isEastward) {
        schedule.add(ScheduleItem(
          time: DateTime(date.year, date.month, date.day, 7, 0),
          activity: 'Get bright light exposure',
          duration: 30,
          notes: 'Go outside or use a light therapy lamp',
        ));
        schedule.add(ScheduleItem(
          time: DateTime(date.year, date.month, date.day, 18, 0),
          activity: 'Avoid bright light',
          duration: 180,
          notes: 'Dim lights, wear blue-light blocking glasses',
        ));
      } else {
        schedule.add(ScheduleItem(
          time: DateTime(date.year, date.month, date.day, 7, 0),
          activity: 'Avoid bright light',
          duration: 120,
          notes: 'Wear sunglasses if going outside',
        ));
        schedule.add(ScheduleItem(
          time: DateTime(date.year, date.month, date.day, 17, 0),
          activity: 'Get bright light exposure',
          duration: 60,
          notes: 'Go outside or use bright indoor lighting',
        ));
      }
    }
    
    return schedule;
  }

  List<ScheduleItem> _createMealSchedule(bool isEastward, DateTime arrival, int days) {
    final schedule = <ScheduleItem>[];
    
    for (int i = 0; i <= days; i++) {
      final date = arrival.add(Duration(days: i));
      
      schedule.add(ScheduleItem(
        time: DateTime(date.year, date.month, date.day, 7, 30),
        activity: 'Breakfast',
        duration: 30,
        notes: 'Protein-rich breakfast helps alertness',
      ));
      schedule.add(ScheduleItem(
        time: DateTime(date.year, date.month, date.day, 12, 30),
        activity: 'Lunch',
        duration: 45,
        notes: 'Balanced meal, avoid heavy carbs',
      ));
      schedule.add(ScheduleItem(
        time: DateTime(date.year, date.month, date.day, 19, 0),
        activity: 'Dinner',
        duration: 45,
        notes: 'Light dinner, carbs can help sleep',
      ));
    }
    
    return schedule;
  }

  List<ScheduleItem> _createSleepSchedule(bool isEastward, DateTime arrival, int days) {
    final schedule = <ScheduleItem>[];
    
    for (int i = 0; i <= days; i++) {
      final date = arrival.add(Duration(days: i));
      
      schedule.add(ScheduleItem(
        time: DateTime(date.year, date.month, date.day, 22, 30),
        activity: 'Begin sleep routine',
        duration: 30,
        notes: 'Dim lights, no screens, relaxation',
      ));
      schedule.add(ScheduleItem(
        time: DateTime(date.year, date.month, date.day, 23, 0),
        activity: 'Target bedtime',
        duration: 480,
        notes: 'Aim for 7-8 hours of sleep',
      ));
    }
    
    return schedule;
  }
}

enum CircadianState {
  waking,
  peakAlertness,
  postLunchDip,
  afternoonPeak,
  physicalPeak,
  windingDown,
  melatoninRising,
  sleeping,
}

enum TravelDirection {
  eastward,
  westward,
}

enum WellnessCategory {
  sleep,
  light,
  nutrition,
  hydration,
  exercise,
  general,
}

enum TipPriority {
  low,
  medium,
  high,
  critical,
}

class CircadianPhase {
  final DateTime bodyClockTime;
  final DateTime localTime;
  final CircadianState bodyState;
  final int hourDifference;
  final String recommendation;
  final bool isAligned;

  CircadianPhase({
    required this.bodyClockTime,
    required this.localTime,
    required this.bodyState,
    required this.hourDifference,
    required this.recommendation,
    required this.isAligned,
  });
}

class JetLagRecoveryPlan {
  final String fromTimeZone;
  final String toTimeZone;
  final int hoursDifference;
  final bool isEastward;
  final int estimatedRecoveryDays;
  final List<WellnessTip> tips;
  final List<ScheduleItem> lightExposureSchedule;
  final List<ScheduleItem> mealSchedule;
  final List<ScheduleItem> sleepSchedule;

  JetLagRecoveryPlan({
    required this.fromTimeZone,
    required this.toTimeZone,
    required this.hoursDifference,
    required this.isEastward,
    required this.estimatedRecoveryDays,
    required this.tips,
    required this.lightExposureSchedule,
    required this.mealSchedule,
    required this.sleepSchedule,
  });
}

class WellnessTip {
  final String id;
  final WellnessCategory category;
  final String title;
  final String description;
  final DateTime? scheduledTime;
  final TipPriority priority;
  bool isCompleted;

  WellnessTip({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    this.scheduledTime,
    required this.priority,
    this.isCompleted = false,
  });
}

class ScheduleItem {
  final DateTime time;
  final String activity;
  final int duration; // in minutes
  final String? notes;

  ScheduleItem({
    required this.time,
    required this.activity,
    required this.duration,
    this.notes,
  });
}
