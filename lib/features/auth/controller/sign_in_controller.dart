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
import '../../../core/constants/app_strings.dart';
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
        errorMessage: AppStrings.enterEmailAndPassword,
      );
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _authService.login(email.trim(), password.trim());

      if (response.token.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: AppStrings.invalidCredentials,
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
        errorMessage: null,
      );
    } catch (e) {
      logger.e('SignInController.signIn error: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppStrings.somethingWentWrong,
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
      throw StateError(AppStrings.apiConfigMissing);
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

      final googleUser = await _googleSignIn.authenticate();

      final idToken = googleUser.authentication.idToken;

      if (idToken == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: AppStrings.apiConfigMissing,
        );
        return;
      }

      final response = await _authService.loginWithSocial('google', idToken);

      if (response.token.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: AppStrings.signInFailed,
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
        errorMessage: null,
      );
    } on GoogleSignInException catch (e) {
      logger.e('Google sign-in error: ${e.code} - ${e.description}');
      if (e.code == GoogleSignInExceptionCode.canceled) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: AppStrings.signInCanceled,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: _getGoogleErrorMessage(e),
        );
      }
    } catch (e) {
      logger.e('Google sign-in error: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: _getGoogleErrorMessage(e),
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
            errorMessage: AppStrings.signInFailed,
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
          errorMessage: null,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: AppStrings.signInFailed,
        );
      }
    } catch (e) {
      logger.e('Apple sign-in error: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppStrings.somethingWentWrong,
      );
    }
  }

  // ── Helper Methods ─────────────────────────────────────────────────────────

  String _getGoogleErrorMessage(dynamic error) {
    final errorStr = error.toString().toLowerCase();

    if (errorStr.contains('canceled') || errorStr.contains('cancelled')) {
      return AppStrings.signInCanceled;
    }
    if (errorStr.contains('network') || errorStr.contains('connection')) {
      return AppStrings.networkError;
    }
    if (errorStr.contains('account reauth') || errorStr.contains('sha')) {
      return AppStrings.apiConfigMissing;
    }
    if (errorStr.contains('timeout')) {
      return AppStrings.requestTimeout;
    }

    return AppStrings.signInFailed;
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
        errorMessage: null,
      );

      logger.d(
        'loadUser: session restored → '
        'userId=${response.userId}, '
        'hasStore=${response.hasStore}, '
        'space=$resolvedSpace',
      );
    } catch (e) {
      logger.w('loadUser: network error, keeping token: $e');
      state = state.copyWith(
        isLoading: false,
        userSpace: space,
        errorMessage: AppStrings.connectionLost,
      );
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

  // ── Clear error ────────────────────────────────────────────────────────────

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  // ── Reset state ────────────────────────────────────────────────────────────

  void reset() {
    state = const SignInState();
  }
}