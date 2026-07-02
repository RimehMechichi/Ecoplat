import 'package:flutter_riverpod/legacy.dart';
import '../../../services/auth_service.dart';
import '../../../services/email_service.dart';
import '../../../core/constants/app_strings.dart';
import '../models/signup_form_vendor.dart';

class SignUpState {
  final bool isLoading;
  final RegisterResponse? registerResponse;
  final String? errorMessage;

  SignUpState({
    this.isLoading = false,
    this.registerResponse,
    this.errorMessage,
  });

  SignUpState copyWith({
    bool? isLoading,
    RegisterResponse? registerResponse,
    String? errorMessage,
  }) {
    return SignUpState(
      isLoading: isLoading ?? this.isLoading,
      registerResponse: registerResponse ?? this.registerResponse,
      errorMessage: errorMessage,
    );
  }
}

class SignUpController extends StateNotifier<SignUpState> {
  final AuthService _authService;

  SignUpController(this._authService) : super(SignUpState());

  Future<void> signUp(
    String email,
    String password,
    String firstName,
    String lastName,
    String userName,
  ) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _authService.register(
        email,
        password,
        firstName,
        lastName,
        userName,
      );

      if (response.success) {
        EmailService.sendWelcomeEmail(
          toEmail: email,
          userName: '$firstName $lastName',
        ).catchError((_) {});
      }

      state = state.copyWith(isLoading: false, registerResponse: response);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppStrings.somethingWentWrong,
      );
    }
  }

  Future<void> signUpVendor(SignupVendorForm vendorForm) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _authService.registerVendor(vendorForm);

      if (response.success) {
        EmailService.sendWelcomeEmail(
          toEmail: vendorForm.email,
          userName: vendorForm.firstName.isNotEmpty
              ? '${vendorForm.firstName} ${vendorForm.lastName}'
              : vendorForm.username,
        ).catchError((_) {});
      }

      state = state.copyWith(isLoading: false, registerResponse: response);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppStrings.somethingWentWrong,
      );
    }
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  void reset() {
    state = SignUpState();
  }
}
