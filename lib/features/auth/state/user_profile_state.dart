import 'package:ecoplat/features/auth/models/user.dart';

class UserProfileState {
  final bool isLoading;
  final User? user;
  final String? error;
  final String? successMessage;

  const UserProfileState({
    this.isLoading = false,
    this.user,
    this.error,
    this.successMessage,
  });

  UserProfileState copyWith({
    bool? isLoading,
    User? user,
    String? error,
    String? successMessage,
  }) {
    return UserProfileState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error:
          error, // If not provided, nullify error (or keep it if logic differs, usually reset on new action)
      successMessage: successMessage,
    );
  }
}
