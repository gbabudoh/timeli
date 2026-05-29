import 'package:hive_flutter/hive_flutter.dart';
import '../features/core/user_model.dart';
import '../features/pulse/pulse_model.dart';
import '../features/golden_window/golden_window_model.dart';
import '../features/jet_lag/jet_lag_model.dart';
import '../features/contacts/contact_model.dart';
import '../features/team/team_model.dart';

class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  Box<User>? _userBox;
  Box<PulseData>? _pulseBox;
  Box<SchedulingGroup>? _schedulingBox;
  Box<Trip>? _tripBox;
  Box<TimeZoneContact>? _contactBox;
  Box<Team>? _teamBox;
  
  bool get isInitialized => _userBox != null && _pulseBox != null;

  /// Initialize Hive database
  Future<bool> initialize() async {
    if (isInitialized) return true;

    try {
      await Hive.initFlutter();
      
      // Register adapters for custom objects
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(UserAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(PulseDataAdapter());
      }
      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(SchedulingGroupAdapter());
      }
      if (!Hive.isAdapterRegistered(3)) {
        Hive.registerAdapter(TripAdapter());
      }
      if (!Hive.isAdapterRegistered(4)) {
        Hive.registerAdapter(TimeZoneContactAdapter());
      }
      if (!Hive.isAdapterRegistered(5)) {
        Hive.registerAdapter(ContactAvailabilityPreferenceAdapter());
      }
      if (!Hive.isAdapterRegistered(6)) {
        Hive.registerAdapter(TeamAdapter());
      }
      if (!Hive.isAdapterRegistered(7)) {
        Hive.registerAdapter(TeamMemberAdapter());
      }
      
      _userBox = await Hive.openBox<User>('users');
      _pulseBox = await Hive.openBox<PulseData>('pulse_data');
      _schedulingBox = await Hive.openBox<SchedulingGroup>('scheduling_groups');
      _tripBox = await Hive.openBox<Trip>('trips');
      _contactBox = await Hive.openBox<TimeZoneContact>('contacts');
      _teamBox = await Hive.openBox<Team>('teams');

      return true;
    } catch (e) {
      print('Failed to initialize Hive: $e');
      return false;
    }
  }

  /// Close the database
  Future<void> close() async {
    await _userBox?.close();
    await _pulseBox?.close();
    await _schedulingBox?.close();
    await _tripBox?.close();
    await _contactBox?.close();
    await _teamBox?.close();
    _userBox = null;
    _pulseBox = null;
    _schedulingBox = null;
    _tripBox = null;
    _contactBox = null;
    _teamBox = null;
  }

  /// Clear all data (for testing/reset purposes)
  Future<void> clearAllData() async {
    await _userBox?.clear();
    await _pulseBox?.clear();
    await _schedulingBox?.clear();
    await _tripBox?.clear();
    await _contactBox?.clear();
    await _teamBox?.clear();
  }

  // User operations
  Future<User?> getUser() async {
    if (_userBox == null || _userBox!.isEmpty) return null;
    return _userBox!.values.first;
  }

  Future<bool> saveUser(User user) async {
    if (_userBox == null) return false;

    try {
      await _userBox!.put('current_user', user);
      return true;
    } catch (e) {
      print('Failed to save user: $e');
      return false;
    }
  }

  Future<bool> deleteUser(String userId) async {
    if (_userBox == null) return false;

    try {
      await _userBox!.delete(userId);
      return true;
    } catch (e) {
      print('Failed to delete user: $e');
      return false;
    }
  }

  // Pulse data operations
  Future<List<PulseData>> getAllPulseData() async {
    if (_pulseBox == null) return [];
    return _pulseBox!.values.toList();
  }

  Future<PulseData?> getPulseData(String timeZone) async {
    if (_pulseBox == null) return null;
    return _pulseBox!.get(timeZone);
  }

  Future<bool> savePulseData(PulseData pulseData) async {
    if (_pulseBox == null) return false;

    try {
      await _pulseBox!.put(pulseData.timeZone, pulseData);
      return true;
    } catch (e) {
      print('Failed to save pulse data: $e');
      return false;
    }
  }

  Future<bool> deletePulseData(String timeZone) async {
    if (_pulseBox == null) return false;

    try {
      await _pulseBox!.delete(timeZone);
      return true;
    } catch (e) {
      print('Failed to delete pulse data: $e');
      return false;
    }
  }

  // Bulk operations
  Future<bool> savePulseDataBatch(List<PulseData> pulseDataList) async {
    if (_pulseBox == null) return false;

    try {
      final Map<String, PulseData> dataMap = {
        for (var data in pulseDataList) data.timeZone: data
      };
      await _pulseBox!.putAll(dataMap);
      return true;
    } catch (e) {
      print('Failed to save pulse data batch: $e');
      return false;
    }
  }

  // Search operations
  Future<List<PulseData>> searchPulseDataByCity(String cityName) async {
    if (_pulseBox == null) return [];
    
    return _pulseBox!.values
        .where((data) => data.cityName.toLowerCase().contains(cityName.toLowerCase()))
        .toList();
  }

  Future<List<PulseData>> getPulseDataByCountry(String countryName) async {
    if (_pulseBox == null) return [];
    
    return _pulseBox!.values
        .where((data) => data.countryName == countryName)
        .toList();
  }

  // Statistics
  Future<int> getUserCount() async {
    return _userBox?.length ?? 0;
  }

  Future<int> getPulseDataCount() async {
    return _pulseBox?.length ?? 0;
  }

  // Maintenance operations
  Future<void> cleanupOldPulseData({int daysOld = 7}) async {
    if (_pulseBox == null) return;

    final cutoffDate = DateTime.now().subtract(Duration(days: daysOld));
    
    try {
      final keysToDelete = <String>[];
      for (var entry in _pulseBox!.toMap().entries) {
        if (entry.value.lastUpdated.isBefore(cutoffDate)) {
          keysToDelete.add(entry.key);
        }
      }
      await _pulseBox!.deleteAll(keysToDelete);
    } catch (e) {
      print('Failed to cleanup old pulse data: $e');
    }
  }

  // Contact operations
  Future<List<TimeZoneContact>> getAllContacts() async {
    if (_contactBox == null) return [];
    return _contactBox!.values.toList();
  }

  Future<TimeZoneContact?> getContact(String id) async {
    if (_contactBox == null) return null;
    return _contactBox!.get(id);
  }

  Future<bool> saveContact(TimeZoneContact contact) async {
    if (_contactBox == null) return false;
    try {
      await _contactBox!.put(contact.id, contact);
      return true;
    } catch (e) {
      print('Failed to save contact: $e');
      return false;
    }
  }

  Future<bool> deleteContact(String id) async {
    if (_contactBox == null) return false;
    try {
      await _contactBox!.delete(id);
      return true;
    } catch (e) {
      print('Failed to delete contact: $e');
      return false;
    }
  }

  Future<List<TimeZoneContact>> getFavoriteContacts() async {
    if (_contactBox == null) return [];
    return _contactBox!.values.where((c) => c.isFavorite).toList();
  }

  // Team operations
  Future<List<Team>> getAllTeams() async {
    if (_teamBox == null) return [];
    return _teamBox!.values.toList();
  }

  Future<Team?> getTeam(String id) async {
    if (_teamBox == null) return null;
    return _teamBox!.get(id);
  }

  Future<bool> saveTeam(Team team) async {
    if (_teamBox == null) return false;
    try {
      team.updatedAt = DateTime.now();
      await _teamBox!.put(team.id, team);
      return true;
    } catch (e) {
      print('Failed to save team: $e');
      return false;
    }
  }

  Future<bool> deleteTeam(String id) async {
    if (_teamBox == null) return false;
    try {
      await _teamBox!.delete(id);
      return true;
    } catch (e) {
      print('Failed to delete team: $e');
      return false;
    }
  }
}