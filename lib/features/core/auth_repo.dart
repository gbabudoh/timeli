import '../../services/local_storage.dart';
import 'user_model.dart';

class AuthRepository {
  static final AuthRepository _instance = AuthRepository._internal();
  factory AuthRepository() => _instance;
  AuthRepository._internal();

  final _storage = LocalStorageService();
  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  /// Initialize the repository
  void initialize() {
    // Load current user if exists
    loadUser();
  }

  /// Create a new user (simplified for demo)
  Future<User?> createUser({
    required String name,
    required String email,
    String? timeZone,
  }) async {
    try {
      final user = User()
        ..name = name
        ..email = email
        ..defaultTimeZone = timeZone ?? 'UTC'
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now();

      final success = await _storage.saveUser(user);
      if (success) {
        _currentUser = user;
        return user;
      }
      return null;
    } catch (e) {
      print('Error creating user: $e');
      return null;
    }
  }

  /// Load existing user (for demo, we'll load the first user)
  Future<User?> loadUser() async {
    try {
      final user = await _storage.getUser();
      _currentUser = user;
      return user;
    } catch (e) {
      print('Error loading user: $e');
      return null;
    }
  }

  /// Update user preferences
  Future<bool> updateUser(User user) async {
    try {
      user.updatedAt = DateTime.now();
      
      final success = await _storage.saveUser(user);
      if (success) {
        _currentUser = user;
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
  }

  /// Add a city to saved cities
  Future<bool> addSavedCity(String cityTimeZone) async {
    if (_currentUser == null) return false;

    if (!_currentUser!.savedCities.contains(cityTimeZone)) {
      _currentUser!.savedCities.add(cityTimeZone);
      return await updateUser(_currentUser!);
    }
    return true;
  }

  /// Remove a city from saved cities
  Future<bool> removeSavedCity(String cityTimeZone) async {
    if (_currentUser == null) return false;

    _currentUser!.savedCities.remove(cityTimeZone);
    return await updateUser(_currentUser!);
  }

  /// Sign out user
  void signOut() {
    _currentUser = null;
  }
}