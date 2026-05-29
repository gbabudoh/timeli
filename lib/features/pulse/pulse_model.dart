import 'package:hive/hive.dart';

part 'pulse_model.g.dart';

@HiveType(typeId: 1)
class PulseData extends HiveObject {
  @HiveField(0)
  String id = DateTime.now().millisecondsSinceEpoch.toString();
  
  @HiveField(1)
  late String timeZone;
  
  @HiveField(2)
  late String cityName;
  
  @HiveField(3)
  late String countryName;
  
  // Current context data
  @HiveField(4)
  String? currentWeather;
  
  @HiveField(5)
  String? localHoliday;
  
  @HiveField(6)
  String? culturalNote;
  
  @HiveField(7)
  String? businessHours;
  
  @HiveField(8)
  String? popularActivity;
  
  // The Pulse statement
  @HiveField(9)
  late String pulseStatement;
  
  @HiveField(10)
  DateTime lastUpdated = DateTime.now();
}

class CityTime {
  final String timeZone;
  final String cityName;
  final String countryName;
  final DateTime currentTime;
  final String formattedTime;
  final String pulseStatement;
  final bool isBusinessHours;
  final String? weatherInfo;

  CityTime({
    required this.timeZone,
    required this.cityName,
    required this.countryName,
    required this.currentTime,
    required this.formattedTime,
    required this.pulseStatement,
    required this.isBusinessHours,
    this.weatherInfo,
  });

  factory CityTime.fromTimeZone(String timeZone) {
    // Parse timezone to get city info
    final parts = timeZone.split('/');
    final cityName = parts.length > 1 ? parts.last.replaceAll('_', ' ') : timeZone;
    final countryName = parts.length > 1 ? parts.first : 'Unknown';
    
    final now = DateTime.now().toUtc();
    // This would use proper timezone conversion in real implementation
    final localTime = now; // Placeholder
    
    final formattedTime = '${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}';
    
    return CityTime(
      timeZone: timeZone,
      cityName: cityName,
      countryName: countryName,
      currentTime: localTime,
      formattedTime: formattedTime,
      pulseStatement: _generatePulseStatement(cityName, localTime),
      isBusinessHours: _isBusinessHours(localTime),
    );
  }

  static String _generatePulseStatement(String cityName, DateTime time) {
    final hour = time.hour;
    
    if (hour >= 6 && hour < 9) {
      return '$cityName is waking up to a new day';
    } else if (hour >= 9 && hour < 12) {
      return '$cityName is in full morning productivity mode';
    } else if (hour >= 12 && hour < 14) {
      return '$cityName is taking a well-deserved lunch break';
    } else if (hour >= 14 && hour < 17) {
      return '$cityName is powering through the afternoon';
    } else if (hour >= 17 && hour < 20) {
      return '$cityName is winding down from the workday';
    } else if (hour >= 20 && hour < 23) {
      return '$cityName is enjoying evening leisure time';
    } else {
      return '$cityName is in peaceful nighttime rest';
    }
  }

  static bool _isBusinessHours(DateTime time) {
    final hour = time.hour;
    final dayOfWeek = time.weekday;
    
    // Monday = 1, Sunday = 7
    return dayOfWeek >= 1 && dayOfWeek <= 5 && hour >= 9 && hour < 17;
  }
}