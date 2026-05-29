import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/pulse/pulse_model.dart';

class ClockState {
  final String localTime;
  final String localDate;
  final String pulseStatement;
  final List<CityTime> savedCities;
  final DateTime lastUpdated;

  ClockState({
    required this.localTime,
    required this.localDate,
    required this.pulseStatement,
    required this.savedCities,
    required this.lastUpdated,
  });

  ClockState copyWith({
    String? localTime,
    String? localDate,
    String? pulseStatement,
    List<CityTime>? savedCities,
    DateTime? lastUpdated,
  }) {
    return ClockState(
      localTime: localTime ?? this.localTime,
      localDate: localDate ?? this.localDate,
      pulseStatement: pulseStatement ?? this.pulseStatement,
      savedCities: savedCities ?? this.savedCities,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class ClockNotifier extends StateNotifier<ClockState> {
  Timer? _timer;
  
  ClockNotifier() : super(_initialState()) {
    _startTimer();
  }

  static ClockState _initialState() {
    final now = DateTime.now();
    return ClockState(
      localTime: _formatTime(now),
      localDate: _formatDate(now),
      pulseStatement: _generateLocalPulseStatement(now),
      savedCities: [
        CityTime.fromTimeZone('America/New_York'),
        CityTime.fromTimeZone('Europe/London'),
        CityTime.fromTimeZone('Asia/Tokyo'),
      ],
      lastUpdated: now,
    );
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateTime();
    });
  }

  void _updateTime() {
    final now = DateTime.now();
    
    // Update saved cities
    final updatedCities = state.savedCities.map((city) {
      return CityTime.fromTimeZone(city.timeZone);
    }).toList();
    
    state = state.copyWith(
      localTime: _formatTime(now),
      localDate: _formatDate(now),
      pulseStatement: _generateLocalPulseStatement(now),
      savedCities: updatedCities,
      lastUpdated: now,
    );
  }

  void addSavedCity(String timeZone) {
    final newCity = CityTime.fromTimeZone(timeZone);
    final updatedCities = [...state.savedCities, newCity];
    
    state = state.copyWith(savedCities: updatedCities);
  }

  void removeSavedCity(String timeZone) {
    final updatedCities = state.savedCities
        .where((city) => city.timeZone != timeZone)
        .toList();
    
    state = state.copyWith(savedCities: updatedCities);
  }

  static String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static String _formatDate(DateTime dateTime) {
    final weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final months = ['January', 'February', 'March', 'April', 'May', 'June', 
                   'July', 'August', 'September', 'October', 'November', 'December'];
    
    return '${weekdays[dateTime.weekday - 1]}, ${months[dateTime.month - 1]} ${dateTime.day}';
  }

  static String _generateLocalPulseStatement(DateTime time) {
    final hour = time.hour;
    final dayOfWeek = time.weekday;
    
    // Weekend vs weekday
    final isWeekend = dayOfWeek == 6 || dayOfWeek == 7;
    
    if (hour >= 5 && hour < 8) {
      return isWeekend 
        ? 'The world is quietly stirring on this peaceful weekend morning'
        : 'Early risers around the globe are starting their productive day';
    } else if (hour >= 8 && hour < 12) {
      return isWeekend
        ? 'Weekend energy is building as people enjoy their free time'
        : 'The global workforce is in full morning momentum';
    } else if (hour >= 12 && hour < 14) {
      return 'Lunch time conversations are happening across continents';
    } else if (hour >= 14 && hour < 17) {
      return isWeekend
        ? 'Weekend adventures are in full swing worldwide'
        : 'Afternoon productivity peaks as the world collaborates';
    } else if (hour >= 17 && hour < 20) {
      return isWeekend
        ? 'Weekend evenings bring relaxation and social gatherings'
        : 'The workday winds down as evening activities begin';
    } else if (hour >= 20 && hour < 23) {
      return 'Evening leisure time connects families and friends globally';
    } else {
      return 'The night shift keeps the world running while others rest';
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final clockProvider = StateNotifierProvider<ClockNotifier, ClockState>((ref) {
  return ClockNotifier();
});