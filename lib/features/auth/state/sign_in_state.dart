import '../models/auth_response.dart';

class SignInState {
  final bool isLoading;
  final AuthResponse? authResponse;
  final String? errorMessage;
  final String? userSpace;

  // Convenience getter
  bool get hasStore => authResponse?.hasStore ?? false;

  const SignInState({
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