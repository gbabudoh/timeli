import 'dart:math';
import 'jet_lag_model.dart';

class JetLagService {
  static final JetLagService _instance = JetLagService._internal();
  factory JetLagService() => _instance;
  JetLagService._internal();

  /// Analyze jet lag for a trip and generate personalized recommendations
  JetLagAnalysis analyzeTrip({
    required String fromTimeZone,
    required String toTimeZone,
    required DateTime departureDate,
    DateTime? returnDate,
  }) {
    final timeZoneDifference = _calculateTimeZoneDifference(fromTimeZone, toTimeZone);
    final direction = _determineDirection(timeZoneDifference);
    final severity = _determineSeverity(timeZoneDifference.abs());
    final estimatedRecoveryDays = _calculateRecoveryDays(timeZoneDifference.abs(), direction);

    final preparationTips = _generatePreparationTips(timeZoneDifference, direction, departureDate);
    final duringFlightTips = _generateDuringFlightTips(timeZoneDifference, direction);
    final arrivalTips = _generateArrivalTips(timeZoneDifference, direction);

    final summary = _generateSummary(timeZoneDifference, direction, severity, estimatedRecoveryDays);

    return JetLagAnalysis(
      timeZoneDifference: timeZoneDifference,
      direction: direction,
      severity: severity,
      estimatedRecoveryDays: estimatedRecoveryDays,
      preparationTips: preparationTips,
      duringFlightTips: duringFlightTips,
      arrivalTips: arrivalTips,
      summary: summary,
    );
  }

  /// Calculate time zone difference in hours
  int _calculateTimeZoneDifference(String fromTimeZone, String toTimeZone) {
    // Simplified time zone offset calculation for demo
    final offsets = {
      'America/New_York': -5,
      'America/Los_Angeles': -8,
      'America/Chicago': -6,
      'America/Denver': -7,
      'Europe/London': 0,
      'Europe/Paris': 1,
      'Europe/Berlin': 1,
      'Europe/Rome': 1,
      'Asia/Tokyo': 9,
      'Asia/Shanghai': 8,
      'Asia/Mumbai': 5,
      'Asia/Dubai': 4,
      'Australia/Sydney': 11,
      'Australia/Melbourne': 11,
    };

    final fromOffset = offsets[fromTimeZone] ?? 0;
    final toOffset = offsets[toTimeZone] ?? 0;

    return toOffset - fromOffset;
  }

  /// Determine travel direction
  JetLagDirection _determineDirection(int timeZoneDifference) {
    if (timeZoneDifference.abs() <= 2) {
      return JetLagDirection.minimal;
    } else if (timeZoneDifference > 0) {
      return JetLagDirection.eastward;
    } else {
      return JetLagDirection.westward;
    }
  }

  /// Determine jet lag severity
  JetLagSeverity _determineSeverity(int hoursDifference) {
    if (hoursDifference <= 2) {
      return JetLagSeverity.none;
    } else if (hoursDifference <= 4) {
      return JetLagSeverity.mild;
    } else if (hoursDifference <= 8) {
      return JetLagSeverity.moderate;
    } else {
      return JetLagSeverity.severe;
    }
  }

  /// Calculate estimated recovery days
  int _calculateRecoveryDays(int hoursDifference, JetLagDirection direction) {
    if (hoursDifference <= 2) return 0;

    // Eastward travel is generally harder
    final baseRecovery = (hoursDifference / 1.5).ceil();
    
    if (direction == JetLagDirection.eastward) {
      return (baseRecovery * 1.2).ceil();
    } else {
      return baseRecovery;
    }
  }

  /// Generate preparation tips
  List<JetLagTip> _generatePreparationTips(int timeZoneDifference, JetLagDirection direction, DateTime departureDate) {
    final tips = <JetLagTip>[];
    final hoursDifference = timeZoneDifference.abs();

    if (hoursDifference <= 2) {
      tips.add(JetLagTip(
        id: 'prep_minimal',
        title: 'Minimal Preparation Needed',
        description: 'With only a ${hoursDifference}h time difference, you\'ll experience minimal jet lag.',
        category: 'general',
        daysBeforeDeparture: 1,
        priority: JetLagTipPriority.low,
        actionText: 'Stay hydrated and get good sleep',
      ));
      return tips;
    }

    // Sleep schedule adjustment
    if (direction == JetLagDirection.eastward) {
      tips.add(JetLagTip(
        id: 'prep_sleep_east',
        title: 'Advance Your Sleep Schedule',
        description: 'Start going to bed and waking up 30-60 minutes earlier each day for 3-4 days before departure.',
        category: 'sleep',
        daysBeforeDeparture: 4,
        recommendedTime: const TimeOfDay(hour: 21, minute: 0),
        priority: JetLagTipPriority.high,
        actionText: 'Set earlier bedtime',
      ));
    } else {
      tips.add(JetLagTip(
        id: 'prep_sleep_west',
        title: 'Delay Your Sleep Schedule',
        description: 'Start going to bed and waking up 30-60 minutes later each day for 3-4 days before departure.',
        category: 'sleep',
        daysBeforeDeparture: 4,
        recommendedTime: const TimeOfDay(hour: 23, minute: 0),
        priority: JetLagTipPriority.high,
        actionText: 'Set later bedtime',
      ));
    }

    // Light exposure
    if (direction == JetLagDirection.eastward) {
      tips.add(JetLagTip(
        id: 'prep_light_east',
        title: 'Morning Light Exposure',
        description: 'Get bright light exposure in the early morning (6-8 AM) and avoid evening light.',
        category: 'light',
        daysBeforeDeparture: 3,
        recommendedTime: const TimeOfDay(hour: 7, minute: 0),
        priority: JetLagTipPriority.medium,
        actionText: 'Get morning sunlight',
      ));
    } else {
      tips.add(JetLagTip(
        id: 'prep_light_west',
        title: 'Evening Light Exposure',
        description: 'Get bright light exposure in the evening (6-8 PM) and sleep in later.',
        category: 'light',
        daysBeforeDeparture: 3,
        recommendedTime: const TimeOfDay(hour: 19, minute: 0),
        priority: JetLagTipPriority.medium,
        actionText: 'Get evening light',
      ));
    }

    // Meal timing
    tips.add(JetLagTip(
      id: 'prep_meals',
      title: 'Adjust Meal Times',
      description: 'Gradually shift your meal times toward your destination\'s schedule.',
      category: 'food',
      daysBeforeDeparture: 2,
      priority: JetLagTipPriority.medium,
      actionText: 'Plan meal schedule',
    ));

    // Hydration
    tips.add(JetLagTip(
      id: 'prep_hydration',
      title: 'Increase Hydration',
      description: 'Start drinking more water 2-3 days before travel. Avoid excessive alcohol and caffeine.',
      category: 'general',
      daysBeforeDeparture: 3,
      priority: JetLagTipPriority.medium,
      actionText: 'Drink more water',
    ));

    // Exercise
    tips.add(JetLagTip(
      id: 'prep_exercise',
      title: 'Maintain Exercise Routine',
      description: 'Keep up regular exercise but avoid intense workouts close to your new bedtime.',
      category: 'exercise',
      daysBeforeDeparture: 7,
      priority: JetLagTipPriority.low,
      actionText: 'Plan workouts',
    ));

    return tips;
  }

  /// Generate during-flight tips
  List<JetLagTip> _generateDuringFlightTips(int timeZoneDifference, JetLagDirection direction) {
    final tips = <JetLagTip>[];
    final hoursDifference = timeZoneDifference.abs();

    if (hoursDifference <= 2) {
      tips.add(JetLagTip(
        id: 'flight_minimal',
        title: 'Standard Flight Comfort',
        description: 'Focus on staying comfortable and hydrated during your flight.',
        category: 'general',
        daysBeforeDeparture: 0,
        priority: JetLagTipPriority.low,
      ));
      return tips;
    }

    // Set watch to destination time
    tips.add(JetLagTip(
      id: 'flight_time',
      title: 'Set Watch to Destination Time',
      description: 'As soon as you board, set your watch and phone to your destination\'s time zone.',
      category: 'general',
      daysBeforeDeparture: 0,
      priority: JetLagTipPriority.high,
      actionText: 'Change time zone',
    ));

    // Sleep strategy
    if (direction == JetLagDirection.eastward) {
      tips.add(JetLagTip(
        id: 'flight_sleep_east',
        title: 'Sleep During Destination Night',
        description: 'Try to sleep when it\'s nighttime at your destination, even if you\'re not tired.',
        category: 'sleep',
        daysBeforeDeparture: 0,
        priority: JetLagTipPriority.critical,
        actionText: 'Use sleep aids if needed',
      ));
    } else {
      tips.add(JetLagTip(
        id: 'flight_sleep_west',
        title: 'Stay Awake During Destination Day',
        description: 'Try to stay awake when it\'s daytime at your destination.',
        category: 'sleep',
        daysBeforeDeparture: 0,
        priority: JetLagTipPriority.high,
        actionText: 'Avoid napping',
      ));
    }

    // Hydration
    tips.add(JetLagTip(
      id: 'flight_hydration',
      title: 'Stay Hydrated',
      description: 'Drink water regularly (8oz per hour). Avoid alcohol and limit caffeine.',
      category: 'general',
      daysBeforeDeparture: 0,
      priority: JetLagTipPriority.high,
      actionText: 'Drink water hourly',
    ));

    // Movement
    tips.add(JetLagTip(
      id: 'flight_movement',
      title: 'Move Regularly',
      description: 'Walk the aisle and do seat exercises every 1-2 hours to improve circulation.',
      category: 'exercise',
      daysBeforeDeparture: 0,
      priority: JetLagTipPriority.medium,
      actionText: 'Set movement reminders',
    ));

    // Light exposure
    tips.add(JetLagTip(
      id: 'flight_light',
      title: 'Manage Light Exposure',
      description: 'Use the window shade strategically - light when it\'s day at destination, dark when it\'s night.',
      category: 'light',
      daysBeforeDeparture: 0,
      priority: JetLagTipPriority.medium,
      actionText: 'Control cabin lighting',
    ));

    return tips;
  }

  /// Generate arrival tips
  List<JetLagTip> _generateArrivalTips(int timeZoneDifference, JetLagDirection direction) {
    final tips = <JetLagTip>[];
    final hoursDifference = timeZoneDifference.abs();

    if (hoursDifference <= 2) {
      tips.add(JetLagTip(
        id: 'arrival_minimal',
        title: 'Enjoy Your Trip',
        description: 'With minimal time difference, you should feel normal within a day.',
        category: 'general',
        daysBeforeDeparture: 0,
        priority: JetLagTipPriority.low,
      ));
      return tips;
    }

    // Immediate light exposure
    tips.add(JetLagTip(
      id: 'arrival_light',
      title: 'Get Natural Light Immediately',
      description: 'Spend time outdoors in natural sunlight as soon as possible after arrival.',
      category: 'light',
      daysBeforeDeparture: 0,
      priority: JetLagTipPriority.critical,
      actionText: 'Go outside',
    ));

    // Sleep schedule
    tips.add(JetLagTip(
      id: 'arrival_sleep',
      title: 'Follow Local Sleep Schedule',
      description: 'Go to bed and wake up according to local time, even if you don\'t feel tired or sleepy.',
      category: 'sleep',
      daysBeforeDeparture: 0,
      priority: JetLagTipPriority.critical,
      actionText: 'Set local bedtime',
    ));

    // Meal timing
    tips.add(JetLagTip(
      id: 'arrival_meals',
      title: 'Eat at Local Meal Times',
      description: 'Have meals according to local time to help reset your internal clock.',
      category: 'food',
      daysBeforeDeparture: 0,
      priority: JetLagTipPriority.high,
      actionText: 'Plan local meals',
    ));

    // Avoid napping
    if (direction == JetLagDirection.eastward) {
      tips.add(JetLagTip(
        id: 'arrival_no_nap_east',
        title: 'Avoid Afternoon Naps',
        description: 'Resist the urge to nap in the afternoon, as this will make it harder to sleep at night.',
        category: 'sleep',
        daysBeforeDeparture: 0,
        priority: JetLagTipPriority.high,
        actionText: 'Stay active instead',
      ));
    }

    // Exercise
    tips.add(JetLagTip(
      id: 'arrival_exercise',
      title: 'Light Exercise',
      description: 'Do light exercise or take walks during daylight hours to help adjust your circadian rhythm.',
      category: 'exercise',
      daysBeforeDeparture: 0,
      priority: JetLagTipPriority.medium,
      actionText: 'Plan daily walks',
    ));

    // Caffeine strategy
    tips.add(JetLagTip(
      id: 'arrival_caffeine',
      title: 'Strategic Caffeine Use',
      description: 'Use caffeine strategically in the morning local time, but avoid it 6+ hours before local bedtime.',
      category: 'general',
      daysBeforeDeparture: 0,
      priority: JetLagTipPriority.medium,
      actionText: 'Time caffeine intake',
    ));

    return tips;
  }

  /// Generate summary
  String _generateSummary(int timeZoneDifference, JetLagDirection direction, JetLagSeverity severity, int recoveryDays) {
    final hoursDifference = timeZoneDifference.abs();
    
    if (hoursDifference <= 2) {
      return 'Great news! With only a ${hoursDifference}h time difference, you\'ll experience minimal jet lag. Just stay hydrated and maintain good sleep habits.';
    }

    final directionText = direction == JetLagDirection.eastward ? 'eastward' : 'westward';
    final difficultyText = direction == JetLagDirection.eastward ? 'more challenging' : 'easier to adjust to';

    return 'You\'re traveling ${hoursDifference}h $directionText, which is typically $difficultyText. '
           'Expect ${severity.displayName.toLowerCase()} with approximately $recoveryDays days to fully adjust. '
           'Following the preparation and arrival tips will significantly reduce your jet lag symptoms.';
  }

  /// Get sample destinations for demo
  List<String> getSampleDestinations() {
    return [
      'America/New_York',
      'America/Los_Angeles',
      'America/Chicago',
      'Europe/London',
      'Europe/Paris',
      'Asia/Tokyo',
      'Asia/Shanghai',
      'Asia/Mumbai',
      'Australia/Sydney',
      'Asia/Dubai',
    ];
  }

  /// Get display name for time zone
  String getTimeZoneDisplayName(String timeZone) {
    final parts = timeZone.split('/');
    if (parts.length > 1) {
      return parts.last.replaceAll('_', ' ');
    }
    return timeZone;
  }

  /// Get current time for time zone (simplified)
  String getCurrentTime(String timeZone) {
    // Simplified for demo - in production use proper timezone package
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  /// Calculate days until departure
  int getDaysUntilDeparture(DateTime departureDate) {
    final now = DateTime.now();
    final difference = departureDate.difference(DateTime(now.year, now.month, now.day));
    return difference.inDays;
  }

  /// Get tips for specific day
  List<JetLagTip> getTipsForDay(JetLagAnalysis analysis, int daysBeforeDeparture) {
    final allTips = [
      ...analysis.preparationTips,
      ...analysis.duringFlightTips,
      ...analysis.arrivalTips,
    ];

    return allTips.where((tip) => tip.daysBeforeDeparture == daysBeforeDeparture).toList();
  }

  /// Get active tips (tips that should be shown now)
  List<JetLagTip> getActiveTips(JetLagAnalysis analysis, DateTime departureDate) {
    final daysUntil = getDaysUntilDeparture(departureDate);
    
    if (daysUntil < 0) {
      // Already departed - show arrival tips
      return analysis.arrivalTips;
    } else if (daysUntil == 0) {
      // Departure day - show flight tips
      return analysis.duringFlightTips;
    } else {
      // Before departure - show relevant preparation tips
      return analysis.preparationTips
          .where((tip) => tip.daysBeforeDeparture <= daysUntil)
          .toList();
    }
  }
}