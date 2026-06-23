import 'dart:io';

import 'package:ecoplat/core/providers/providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../models/auth_response.dart';
import '../../../services/auth_local_storage.dart';
import '../../../services/auth_service.dart';
import '../../../core/utils/logger.dart';

class SignInState {
  final bool isLoading;
  final AuthResponse? authResponse;
  final String? errorMessage;
  final String? userSpace;

  SignInState({
    this.isLoading = false,
    this.authResponse,
    this.errorMessage,
    this.userSpace,
  });

  SignInState copyWith({
    bool? isLoading,
    AuthResponse? authResponse,
    String? errorMessage,
    String? userSpace,
  }) {
    return SignInState(
      isLoading: isLoading ?? this.isLoading,
      authResponse: authResponse ?? this.authResponse,
      errorMessage: errorMessage,
      userSpace: userSpace ?? this.userSpace,
    );
  }
}

class SignInController extends StateNotifier<SignInState> {
  final AuthService _authService;

  final Ref ref;
  SignInController(this._authService, this.ref) : super(SignInState());

  Future<void> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _authService.login(email, password);
      logger.d(
        "Auth response id store  ${response.userId} ${response.hasStore}",
      );

      // If user is a store, fetch store profile
      if (response.hasStore) {
        final store = await _authService.getStoreById(response.userId);

        logger.d(
          "Store complete profile ?:: ${store.checkCompleteProfileStore()}",
        );
        ref.read(profileCompletedProvider.notifier).state = store
            .checkCompleteProfileStore();
      }
      await AuthLocalStorage.saveUser(response);
      state = state.copyWith(isLoading: false, authResponse: response);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst("Exception: ", ""),
      );
    }
  }

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  Future<void> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await _googleSignIn.initialize(
        serverClientId: kIsWeb || Platform.isAndroid
            ? dotenv.env['WEB_CLIENT_ID']
            : null,
      );

      const scopes = [
        'https://www.googleapis.com/auth/userinfo.email',
        'https://www.googleapis.com/auth/userinfo.profile',
        'openid',
      ];
      final googleUser = await _googleSignIn.authenticate(scopeHint: scopes);

      final googleAuthentication = googleUser.authentication;
      final idToken = googleAuthentication.idToken;
      final googleAuthorization = await googleUser.authorizationClient
          .authorizationForScopes(scopes);

      if (googleAuthorization == null) {
        // Deal with the case where this scope is not approved (I don't even know if it's possible as it's a basic OAuth2.0 scope for google).
      }

      final accessToken = googleAuthorization?.accessToken;

      logger.d("AUTH TOKEn :: $accessToken");
      if (accessToken != null && idToken != null) {
        final response = await _authService.loginWithSocial("google", idToken);

        logger.d(
          "Reponse in controller after login with google ${response.userEmail}",
        );
        await AuthLocalStorage.saveUser(response);

        state = state.copyWith(isLoading: false, authResponse: response);
      } else {
        state = state.copyWith(isLoading: false, authResponse: null);
      }
    } catch (e) {
      logger.e('ERROR ${e.toString()}');
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> signInWithApple() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        /*
        webAuthenticationOptions: WebAuthenticationOptions(
          clientId: 'com.your.app.service',
          redirectUri: Uri.parse('https://ecoplat.tn/apple/callback'),
        ),
        */
      );

      logger.d("APPLE CREDENTIAL :: $credential");

      final idToken = credential.identityToken;
      if (idToken != null) {
        final response = await _authService.loginWithSocial("apple", idToken);

        logger.d(
          "Response in controller after login with apple ${response.userEmail}",
        );
        await AuthLocalStorage.saveUser(response);

        state = state.copyWith(isLoading: false, authResponse: response);
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: "Apple Sign In failed: No token",
        );
      }
    } catch (e) {
      logger.e('Apple Sign In Error ${e.toString()}');
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> loadUser() async {
    final user = await AuthLocalStorage.getUser();
    final userSpace = await AuthLocalStorage.getUserSpace();
    if (user != null) {
      state = state.copyWith(authResponse: user, userSpace: userSpace);
    }
  }

  Future<void> logout() async {
    await AuthLocalStorage.clearUser();
    state = SignInState();
  }
}
