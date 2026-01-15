import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:developer' as developer;
import '../../../core/models/user_model.dart';
import '../../../core/services/storage_service.dart';
import 'auth_service.dart';
import '../services/google_auth_service.dart';
import '../services/apple_auth_service.dart';

// Auth State
class AuthState {
  final bool isAuthenticated;
  final UserModel? user;
  final bool isLoading;
  final String? error;
  final bool isOffline;

  AuthState({
    this.isAuthenticated = false,
    this.user,
    this.isLoading = false,
    this.error,
    this.isOffline = false,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    UserModel? user,
    bool? isLoading,
    String? error,
    bool? isOffline,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isOffline: isOffline ?? this.isOffline,
    );
  }
}

// Auth Notifier
class AuthNotifier extends Notifier<AuthState> {
  final AuthService _authService = AuthService();
  final StorageService _storageService = StorageService();
  final GoogleAuthService _googleAuthService = GoogleAuthService();
  final AppleAuthService _appleAuthService = AppleAuthService();

  @override
  AuthState build() {
    // Inicia la verificación de autenticación de forma asíncrona
    Future.microtask(() => checkAuthStatus());
    return AuthState(isLoading: true);
  }

  // Check if user is authenticated with cache-first approach
  Future<void> checkAuthStatus() async {
    developer.log('Checking auth status', name: 'AuthNotifier.checkAuthStatus');

    try {
      // 1. Load user from cache immediately (instant UI)
      final cachedUserData = await _storageService.getUserCache();

      if (cachedUserData != null) {
        final cachedUser = UserModel.fromJson(cachedUserData);
        developer.log(
          'Loaded user from cache: ${cachedUser.username}',
          name: 'AuthNotifier.checkAuthStatus',
        );
        state = state.copyWith(
          isAuthenticated: true,
          user: cachedUser,
          isLoading: false,
          isOffline: false,
        );
      }

      // 2. Check if token exists and is not expired
      final hasToken = await _authService.isAuthenticated();

      if (!hasToken) {
        developer.log(
          'No valid token, clearing state',
          name: 'AuthNotifier.checkAuthStatus',
        );
        state = state.copyWith(
          isAuthenticated: false,
          user: null,
          isLoading: false,
          isOffline: false,
        );
        return;
      }

      // 3. Check if token is expired
      final isExpired = await _storageService.isTokenExpired();
      if (isExpired) {
        developer.log(
          'Token expired, need refresh or re-login',
          name: 'AuthNotifier.checkAuthStatus',
        );
        // Token refresh is handled automatically by ApiService interceptor
        // If refresh fails, ApiService will throw and we'll catch it below
      }

      // 4. Fetch fresh user data from backend in background
      try {
        final freshUser = await _authService.getCurrentUser();
        developer.log(
          'Fresh user data fetched: ${freshUser.username}',
          name: 'AuthNotifier.checkAuthStatus',
        );

        // 5. Compare with cache and update if different
        final freshUserJson = freshUser.toJson();
        final hasChanges =
            cachedUserData == null ||
            cachedUserData['username'] != freshUserJson['username'] ||
            cachedUserData['email'] != freshUserJson['email'] ||
            cachedUserData['profile']?['avatar_url'] !=
                freshUserJson['profile']?['avatar_url'] ||
            cachedUserData['profile']?['banner_url'] !=
                freshUserJson['profile']?['banner_url'] ||
            cachedUserData['profile']?['display_name'] !=
                freshUserJson['profile']?['display_name'] ||
            cachedUserData['profile']?['bio'] !=
                freshUserJson['profile']?['bio'];

        if (hasChanges) {
          developer.log(
            'User data changed, updating cache',
            name: 'AuthNotifier.checkAuthStatus',
          );
          await _storageService.saveUserCache(freshUserJson);
        }

        state = state.copyWith(
          isAuthenticated: true,
          user: freshUser,
          isLoading: false,
          isOffline: false,
        );
      } catch (e) {
        // If backend call fails (no internet, server down, etc.)
        // Keep cached data and mark as offline
        developer.log(
          'Backend fetch failed, using cached data (offline mode)',
          name: 'AuthNotifier.checkAuthStatus',
          error: e,
        );

        if (cachedUserData != null) {
          state = state.copyWith(
            isAuthenticated: true,
            isLoading: false,
            isOffline: true,
          );
        } else {
          // No cache and can't reach backend = not authenticated
          state = state.copyWith(
            isAuthenticated: false,
            user: null,
            isLoading: false,
            isOffline: true,
          );
        }
      }
    } catch (e, stackTrace) {
      developer.log(
        'Auth check failed critically',
        name: 'AuthNotifier.checkAuthStatus',
        error: e,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isAuthenticated: false,
        user: null,
        isLoading: false,
        error: e.toString(),
        isOffline: true,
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
    state = state.copyWith(isLoading: true, error: null, isOffline: false);
    try {
      final authResponse = await _authService.login(
        username: username,
        password: password,
      );
      developer.log(
        'Login successful, user: ${authResponse.user.username}',
        name: 'AuthNotifier.login',
      );

      // Save user to cache
      await _storageService.saveUserCache(authResponse.user.toJson());

      state = state.copyWith(
        isAuthenticated: true,
        user: authResponse.user,
        isLoading: false,
        isOffline: false,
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

      // Clear all caches
      await _storageService.deleteUserCache();
      await _storageService.clearTimelineCache();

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

      // Update cache
      await _storageService.saveUserCache(user.toJson());

      state = state.copyWith(user: user, isOffline: false);
    } catch (e, stackTrace) {
      developer.log(
        'User refresh failed',
        name: 'AuthNotifier.refreshUser',
        error: e,
        stackTrace: stackTrace,
      );
      state = state.copyWith(error: e.toString(), isOffline: true);
    }
  }

  // Login with Google
  Future<void> loginWithGoogle() async {
    developer.log('Starting Google login', name: 'AuthNotifier.loginWithGoogle');
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Get Google ID token
      final idToken = await _googleAuthService.signIn();
      
      if (idToken == null) {
        throw Exception('Google Sign-In was cancelled or failed');
      }

      // Send token to backend
      final response = await _authService.socialLogin(
        provider: 'google',
        idToken: idToken,
      );

      // Save user cache
      await _storageService.saveUserCache(response.user.toJson());

      state = state.copyWith(
        isAuthenticated: true,
        user: response.user,
        isLoading: false,
        isOffline: false,
      );

      developer.log(
        'Google login successful: ${response.user.username}',
        name: 'AuthNotifier.loginWithGoogle',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Google login failed',
        name: 'AuthNotifier.loginWithGoogle',
        error: e,
        stackTrace: stackTrace,
      );
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  // Login with Apple
  Future<void> loginWithApple() async {
    developer.log('Starting Apple login', name: 'AuthNotifier.loginWithApple');
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Check if Apple Sign-In is available
      if (!_appleAuthService.isAvailable()) {
        throw Exception('Apple Sign-In is not available on this platform');
      }

      // Get Apple ID token
      final idToken = await _appleAuthService.signIn();
      
      if (idToken == null) {
        throw Exception('Apple Sign-In was cancelled or failed');
      }

      // Send token to backend
      final response = await _authService.socialLogin(
        provider: 'apple',
        idToken: idToken,
      );

      // Save user cache
      await _storageService.saveUserCache(response.user.toJson());

      state = state.copyWith(
        isAuthenticated: true,
        user: response.user,
        isLoading: false,
        isOffline: false,
      );

      developer.log(
        'Apple login successful: ${response.user.username}',
        name: 'AuthNotifier.loginWithApple',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Apple login failed',
        name: 'AuthNotifier.loginWithApple',
        error: e,
        stackTrace: stackTrace,
      );
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }
}

// Provider
final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
