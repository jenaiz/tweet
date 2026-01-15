import 'package:google_sign_in/google_sign_in.dart';
import 'dart:developer' as developer;

/// Service for handling Google Sign-In authentication
class GoogleAuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'profile',
    ],
  );

  /// Sign in with Google and return the ID token
  /// Returns null if the user cancels or an error occurs
  Future<String?> signIn() async {
    try {
      developer.log('Starting Google Sign-In', name: 'GoogleAuthService');
      
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        developer.log('User cancelled Google Sign-In', name: 'GoogleAuthService');
        return null;
      }

      developer.log(
        'Google Sign-In successful: ${googleUser.email}',
        name: 'GoogleAuthService',
      );

      // Obtain the auth details
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Get the ID token
      final String? idToken = googleAuth.idToken;
      
      if (idToken == null) {
        developer.log(
          'Failed to get ID token from Google',
          name: 'GoogleAuthService',
        );
        return null;
      }

      developer.log('Got Google ID token', name: 'GoogleAuthService');
      return idToken;
    } catch (e, stackTrace) {
      developer.log(
        'Error during Google Sign-In: $e',
        name: 'GoogleAuthService',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Sign out from Google
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      developer.log('Google Sign-Out successful', name: 'GoogleAuthService');
    } catch (e) {
      developer.log(
        'Error during Google Sign-Out: $e',
        name: 'GoogleAuthService',
        error: e,
      );
    }
  }

  /// Disconnect Google account (revoke access)
  Future<void> disconnect() async {
    try {
      await _googleSignIn.disconnect();
      developer.log(
        'Google account disconnected',
        name: 'GoogleAuthService',
      );
    } catch (e) {
      developer.log(
        'Error disconnecting Google account: $e',
        name: 'GoogleAuthService',
        error: e,
      );
    }
  }

  /// Check if user is currently signed in with Google
  Future<bool> isSignedIn() async {
    return await _googleSignIn.isSignedIn();
  }

  /// Get current Google user (if signed in)
  GoogleSignInAccount? get currentUser => _googleSignIn.currentUser;
}
