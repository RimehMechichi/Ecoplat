


import '../models/auth_response.dart';

class AuthState {
  final bool isLoading;
  final AuthResponse? authResponse;
  final String? errorMessage;

  AuthState({
    this.isLoading = false,
    this.authResponse,
    this.errorMessage,
  });

  AuthState copyWith({
    bool? isLoading,
    AuthResponse? authResponse,
    String? errorMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      authResponse: authResponse ?? this.authResponse,
      errorMessage: errorMessage,
    );
  }
}
