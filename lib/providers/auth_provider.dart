import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/core/user_model.dart';
import '../features/core/auth_repo.dart';

class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;

  AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepo;

  AuthNotifier(this._authRepo) : super(AuthState()) {
    _loadUser();
  }

  Future<void> _loadUser() async {
    state = state.copyWith(isLoading: true);
    
    try {
      final user = await _authRepo.loadUser();
      state = state.copyWith(
        user: user,
        isAuthenticated: user != null,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );
    }
  }

  Future<bool> createUser({
    required String name,
    required String email,
    String? timeZone,
  }) async {
    state = state.copyWith(isLoading: true);
    
    try {
      final user = await _authRepo.createUser(
        name: name,
        email: email,
        timeZone: timeZone,
      );
      
      if (user != null) {
        state = state.copyWith(
          user: user,
          isAuthenticated: true,
          isLoading: false,
        );
        return true;
      } else {
        state = state.copyWith(
          error: 'Failed to create user',
          isLoading: false,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );
      return false;
    }
  }

  Future<bool> updateUser(User user) async {
    state = state.copyWith(isLoading: true);
    
    try {
      final success = await _authRepo.updateUser(user);
      
      if (success) {
        state = state.copyWith(
          user: user,
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          error: 'Failed to update user',
          isLoading: false,
        );
      }
      
      return success;
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );
      return false;
    }
  }

  Future<bool> addSavedCity(String cityTimeZone) async {
    if (state.user == null) return false;
    
    try {
      return await _authRepo.addSavedCity(cityTimeZone);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> removeSavedCity(String cityTimeZone) async {
    if (state.user == null) return false;
    
    try {
      return await _authRepo.removeSavedCity(cityTimeZone);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  void signOut() {
    _authRepo.signOut();
    state = AuthState();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return AuthNotifier(authRepo);
});