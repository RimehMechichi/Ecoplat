import 'dart:io';

import 'package:ecoplat/core/providers/providers.dart';
import 'package:ecoplat/features/store_features/dashboard/controller/dashboard_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../state/sign_in_state.dart';
import '../../../core/constants/auth_local_storage.dart';
import '../../../core/constants/app_constants.dart';
import '../../../services/auth_service.dart';
import '../../../services/email_service.dart';
import '../../../core/utils/logger.dart';
import '../models/auth_response.dart';

class SignInController extends StateNotifier<SignInState> {
  final AuthService _authService;
  final Ref ref;

  SignInController(this._authService, this.ref) : super(const SignInState());

  // ── Email / password ───────────────────────────────────────────────────────

  Future<void> signIn(String email, String password) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Please enter your email and password.',
      );
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _authService.login(email.trim(), password.trim());

      if (response.token.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Incorrect email or password.',
        );
        return;
      }

      await AuthLocalStorage.saveToken(response.token);
      await _loadFreshUserData(response);

      final space = response.hasStore ? 'store' : 'client';
      await AuthLocalStorage.saveUserSpace(space);
      _sendWelcomeEmail(response, fallbackEmail: email.trim());

      await Future.delayed(
        const Duration(milliseconds: AppConstants.postLoginDelayMs),
      );

      state = state.copyWith(
        isLoading: false,
        authResponse: response,
        userSpace: space,
      );
    } catch (e) {
      logger.e('SignInController.signIn error: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  // ── Google ─────────────────────────────────────────────────────────────────

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _googleSignInInitialized = false;

  Future<void> _ensureGoogleSignInInitialized() async {
    if (_googleSignInInitialized) return;

    final webClientId = dotenv.env['WEB_CLIENT_ID'];
    if (webClientId == null || webClientId.isEmpty) {
      throw StateError('Missing WEB_CLIENT_ID in environment configuration.');
    }

    await _googleSignIn.initialize(
      serverClientId: kIsWeb || Platform.isAndroid ? webClientId : null,
    );
    _googleSignInInitialized = true;
  }

  Future<void> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _ensureGoogleSignInInitialized();

      // v7+: signIn() was replaced by authenticate(). On user cancellation
      // this throws a GoogleSignInException(code: canceled) instead of
      // returning null — handled in the catch blocks below.
      final googleUser = await _googleSignIn.authenticate();

      // authentication is now a synchronous getter (no await).
      final idToken = googleUser.authentication.idToken;

      if (idToken == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessage:
              'Google Sign-In configuration error: missing ID token.',
        );
        return;
      }

      // Send token to your backend
      final response = await _authService.loginWithSocial('google', idToken);

      if (response.token.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Google sign-in failed. Please try again.',
        );
        return;
      }

      await AuthLocalStorage.saveToken(response.token);
      await _loadFreshUserData(response);

      final space = response.hasStore ? 'store' : 'client';
      await AuthLocalStorage.saveUserSpace(space);
      _sendWelcomeEmail(
        response,
        fallbackEmail: googleUser.email,
        fallbackName: googleUser.displayName,
      );

      await Future.delayed(
        const Duration(milliseconds: AppConstants.postLoginDelayMs),
      );

      state = state.copyWith(
        isLoading: false,
        authResponse: response,
        userSpace: space,
      );
    } on GoogleSignInException catch (e) {
      logger.e('Google sign-in error: ${e.code} - ${e.description}');
      if (e.code == GoogleSignInExceptionCode.canceled) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Google sign-in cancelled.',
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: _getUserFriendlyErrorMessage(e),
        );
      }
    } catch (e) {
      logger.e('Google sign-in error: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: _getUserFriendlyErrorMessage(e),
      );
    }
  }

  // ── Apple ──────────────────────────────────────────────────────────────────

  Future<void> signInWithApple() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final idToken = credential.identityToken;
      if (idToken != null) {
        final response = await _authService.loginWithSocial('apple', idToken);

        if (response.token.isEmpty) {
          state = state.copyWith(
            isLoading: false,
            errorMessage: 'Apple sign-in failed.',
          );
          return;
        }

        await AuthLocalStorage.saveToken(response.token);
        await _loadFreshUserData(response);

        final space = response.hasStore ? 'store' : 'client';
        await AuthLocalStorage.saveUserSpace(space);
        _sendWelcomeEmail(
          response,
          fallbackEmail: credential.email,
          fallbackName:
              '${credential.givenName ?? ''} ${credential.familyName ?? ''}',
        );

        await Future.delayed(
          const Duration(milliseconds: AppConstants.postLoginDelayMs),
        );

        state = state.copyWith(
          isLoading: false,
          authResponse: response,
          userSpace: space,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Apple Sign In failed: No token',
        );
      }
    } catch (e) {
      logger.e('Apple sign-in error: $e');
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  // ── Helper Methods ─────────────────────────────────────────────────────────

  String _getUserFriendlyErrorMessage(dynamic error) {
    final errorStr = error.toString().toLowerCase();

    if (errorStr.contains('canceled') || errorStr.contains('cancelled')) {
      return 'Sign-in was cancelled.';
    }
    if (errorStr.contains('network')) {
      return 'Network error. Please check your connection.';
    }
    if (errorStr.contains('account reauth')) {
      return 'Google Sign-In configuration error. Please contact support.';
    }
    if (errorStr.contains('sha')) {
      return 'App configuration error. Please contact support.';
    }

    return 'Google sign-in failed. Please try again.';
  }

  void _sendWelcomeEmail(
    AuthResponse response, {
    String? fallbackEmail,
    String? fallbackName,
  }) {
    final toEmail = response.userEmail.isNotEmpty
        ? response.userEmail
        : fallbackEmail?.trim() ?? '';
    if (toEmail.isEmpty) return;

    final userName = response.userDisplayName.isNotEmpty
        ? response.userDisplayName
        : response.userNicename.isNotEmpty
        ? response.userNicename
        : (fallbackName?.trim().isNotEmpty ?? false)
        ? fallbackName!.trim()
        : toEmail.split('@').first;

    EmailService.sendWelcomeEmail(
      toEmail: toEmail,
      userName: userName,
      token: response.token,
    ).catchError((e) {
      logger.w('Welcome email failed: $e');
    });
  }

  Future<void> _loadFreshUserData(AuthResponse response) async {
    if (response.userId <= 0) return;

    try {
      if (response.hasStore) {
        final store = await _authService.getStoreById(response.userId);
        ref.read(profileCompletedProvider.notifier).state = store
            .checkCompleteProfileStore();

        // Invalidate dashboard so it re-fetches for THIS vendor
        ref.invalidate(dashboardControllerProvider);
      }

      await ref
          .read(userProfileControllerProvider.notifier)
          .loadUser(response.userId, response.token, forceRefresh: true);

      logger.d('Fresh user data loaded for userId=${response.userId}');
    } catch (e) {
      logger.e('Failed to load fresh user data: $e');
    }
  }

  // ── Restore session on app start ───────────────────────────────────────────

  Future<void> loadUser() async {
    final token = await AuthLocalStorage.getToken();
    final space = await AuthLocalStorage.getUserSpace();

    if (token == null || token.isEmpty) {
      logger.d('loadUser: no saved token → show welcome');
      state = state.copyWith(isLoading: false, userSpace: space);
      return;
    }

    logger.d('loadUser: token found, restoring session…');
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _authService.refreshAuthFromToken(token);

      if (response.token.isEmpty || response.userId <= 0) {
        logger.w('loadUser: invalid token response → clearing');
        await AuthLocalStorage.clearToken();
        state = state.copyWith(isLoading: false, userSpace: space);
        return;
      }

      await _loadFreshUserData(response);

      final resolvedSpace = response.hasStore ? 'store' : 'client';
      await AuthLocalStorage.saveUserSpace(resolvedSpace);

      state = state.copyWith(
        isLoading: false,
        authResponse: response,
        userSpace: resolvedSpace,
      );

      logger.d(
        'loadUser: session restored → '
        'userId=${response.userId}, '
        'hasStore=${response.hasStore}, '
        'space=$resolvedSpace',
      );
    } catch (e) {
      logger.w('loadUser: network error, keeping token: $e');
      state = state.copyWith(isLoading: false, userSpace: space);
    }
  }

  // ── Logout ─────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    await AuthLocalStorage.clearUser();
    ref.read(userProfileControllerProvider.notifier).clear();
    ref.read(profileCompletedProvider.notifier).state = false;
    ref.invalidate(dashboardControllerProvider);
    state = const SignInState();
  }
}
