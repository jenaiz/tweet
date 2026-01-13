import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:developer' as developer;
import '../../../core/models/user_model.dart';
import 'auth_service.dart';

// Auth State
class AuthState {
  final bool isAuthenticated;
  final UserModel? user;
  final bool isLoading;
  final String? error;

  AuthState({
    this.isAuthenticated = false,
    this.user,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    UserModel? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// Auth Notifier
class AuthNotifier extends Notifier<AuthState> {
  final AuthService _authService = AuthService();

  @override
  AuthState build() {
    // Inicia la verificación de autenticación de forma asíncrona
    Future.microtask(() => checkAuthStatus());
    return AuthState();
  }

  // Check if user is authenticated
  Future<void> checkAuthStatus() async {
    developer.log('Checking auth status', name: 'AuthNotifier.checkAuthStatus');
    state = state.copyWith(isLoading: true);
    try {
      final isAuth = await _authService.isAuthenticated();
      developer.log(
        'Is authenticated: $isAuth',
        name: 'AuthNotifier.checkAuthStatus',
      );

      if (isAuth) {
        final user = await _authService.getCurrentUser();
        developer.log(
          'User retrieved: ${user.username}',
          name: 'AuthNotifier.checkAuthStatus',
        );
        state = state.copyWith(
          isAuthenticated: true,
          user: user,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isAuthenticated: false, isLoading: false);
      }
    } catch (e, stackTrace) {
      developer.log(
        'Auth check failed',
        name: 'AuthNotifier.checkAuthStatus',
        error: e,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isAuthenticated: false,
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // Register
  Future<void> register({
    required String email,
    required String username,
    required String password,
  }) async {
    developer.log(
      'Starting registration for: $email',
      name: 'AuthNotifier.register',
    );
    state = state.copyWith(isLoading: true, error: null);
    try {
      final authResponse = await _authService.register(
        email: email,
        username: username,
        password: password,
      );
      developer.log(
        'Registration successful, user: ${authResponse.user.username}',
        name: 'AuthNotifier.register',
      );
      state = state.copyWith(
        isAuthenticated: true,
        user: authResponse.user,
        isLoading: false,
      );
    } catch (e, stackTrace) {
      developer.log(
        'Registration failed',
        name: 'AuthNotifier.register',
        error: e,
        stackTrace: stackTrace,
      );
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  // Login
  Future<void> login({
    required String username,
    required String password,
  }) async {
    developer.log('Starting login for: $username', name: 'AuthNotifier.login');
    state = state.copyWith(isLoading: true, error: null);
    try {
      final authResponse = await _authService.login(
        username: username,
        password: password,
      );
      developer.log(
        'Login successful, user: ${authResponse.user.username}',
        name: 'AuthNotifier.login',
      );
      state = state.copyWith(
        isAuthenticated: true,
        user: authResponse.user,
        isLoading: false,
      );
    } catch (e, stackTrace) {
      developer.log(
        'Login failed',
        name: 'AuthNotifier.login',
        error: e,
        stackTrace: stackTrace,
      );
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  // Logout
  Future<void> logout() async {
    developer.log('Logging out', name: 'AuthNotifier.logout');
    try {
      await _authService.logout();
      state = AuthState();
      developer.log('Logout successful', name: 'AuthNotifier.logout');
    } catch (e, stackTrace) {
      developer.log(
        'Logout failed',
        name: 'AuthNotifier.logout',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  // Refresh User
  Future<void> refreshUser() async {
    developer.log('Refreshing user', name: 'AuthNotifier.refreshUser');
    try {
      final user = await _authService.getCurrentUser();
      developer.log(
        'User refreshed: ${user.username}',
        name: 'AuthNotifier.refreshUser',
      );
      state = state.copyWith(user: user);
    } catch (e, stackTrace) {
      developer.log(
        'User refresh failed',
        name: 'AuthNotifier.refreshUser',
        error: e,
        stackTrace: stackTrace,
      );
      state = state.copyWith(error: e.toString());
    }
  }
}

// Provider
final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
