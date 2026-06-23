// lib/features/profile/views/change_password_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _currentPasswordController;
  late TextEditingController _newPasswordController;
  late TextEditingController _confirmPasswordController;
  bool _isLoading = false;
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _currentPasswordController = TextEditingController();
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authState = ref.read(signInControllerProvider);
      final user = authState.authResponse;

      if (user == null) {
        throw Exception(AppStrings.userNotLoggedIn);
      }

     /* await ref.read(userProfileControllerProvider.notifier).changePassword(
        userId: user.userId,
        token: user.token,
        currentPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
      );*/

      if (mounted) {
        final state = ref.read(userProfileControllerProvider);
        if (state.error != null) {
          SnackbarService.showError(context, state.error!);
        } else {
          SnackbarService.showSuccess(context, AppStrings.passwordChanged);
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        SnackbarService.showError(
          context,
          '${AppStrings.errorChangingPassword}: $e',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.changePassword,
          style: AppTextStyles.headline5,
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                controller: _currentPasswordController,
                label: AppStrings.currentPassword,
                hint: AppStrings.enterCurrentPassword,
                obscureText: _obscureCurrentPassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureCurrentPassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: () {
                    setState(() => _obscureCurrentPassword = !_obscureCurrentPassword);
                  },
                ),
                validator: (value) => 
                    value == null || value.isEmpty ? AppStrings.fieldRequired : null,
              ),
              const SizedBox(height: AppDimensions.paddingM),
              CustomTextField(
                controller: _newPasswordController,
                label: AppStrings.newPassword,
                hint: AppStrings.enterNewPassword,
                obscureText: _obscureNewPassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureNewPassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: () {
                    setState(() => _obscureNewPassword = !_obscureNewPassword);
                  },
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppStrings.fieldRequired;
                  }
                  if (value.length < 6) {
                    return AppStrings.passwordTooShort;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppDimensions.paddingM),
              CustomTextField(
                controller: _confirmPasswordController,
                label: AppStrings.confirmPassword,
                hint: AppStrings.confirmNewPassword,
                obscureText: _obscureConfirmPassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: () {
                    setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                  },
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppStrings.fieldRequired;
                  }
                  if (value != _newPasswordController.text) {
                    return AppStrings.passwordsDoNotMatch;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppDimensions.paddingL),
              CustomButton(
                text: AppStrings.changePassword,
                onPressed: _changePassword,
                isLoading: _isLoading,
                icon: Icons.lock,
              ),
            ],
          ),
        ),
      ),
    );
  }
}