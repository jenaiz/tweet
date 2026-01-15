import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'dart:developer' as developer;
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Service for handling Apple Sign-In authentication
class AppleAuthService {
  /// Sign in with Apple and return the ID token
  /// Returns null if the user cancels or an error occurs
  Future<String?> signIn() async {
    try {
      developer.log('Starting Apple Sign-In', name: 'AppleAuthService');

      // Check if Apple Sign-In is available
      if (!kIsWeb && !Platform.isIOS && !Platform.isMacOS) {
        developer.log(
          'Apple Sign-In is only available on iOS, macOS, and Web',
          name: 'AppleAuthService',
        );
        return null;
      }

      // Trigger the authentication flow
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        webAuthenticationOptions: kIsWeb
            ? WebAuthenticationOptions(
                clientId: 'YOUR_SERVICE_ID', // Configure in Settings
                redirectUri: Uri.parse('YOUR_REDIRECT_URI'),
              )
            : null,
      );

      developer.log(
        'Apple Sign-In successful: ${credential.userIdentifier}',
        name: 'AppleAuthService',
      );

      // Get the ID token
      final String? idToken = credential.identityToken;

      if (idToken == null) {
        developer.log(
          'Failed to get ID token from Apple',
          name: 'AppleAuthService',
        );
        return null;
      }

      developer.log('Got Apple ID token', name: 'AppleAuthService');
      return idToken;
    } catch (e, stackTrace) {
      developer.log(
        'Error during Apple Sign-In: $e',
        name: 'AppleAuthService',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Check if Apple Sign-In is available on this platform
  bool isAvailable() {
    if (kIsWeb) return true;
    if (Platform.isIOS || Platform.isMacOS) return true;
    return false;
  }
}
