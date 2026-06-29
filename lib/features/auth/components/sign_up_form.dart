import '../../Welcome_main/client_nav_bar.dart';
import 'package:flutter/material.dart';

import '../../../core/core.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class SignUpForm extends ConsumerStatefulWidget {
  const SignUpForm({super.key});

  @override
  ConsumerState<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends ConsumerState<SignUpForm> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureText = true;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(signUpControllerProvider);
    final controller = ref.read(signUpControllerProvider.notifier);

    if (state.registerResponse != null && state.registerResponse!.success) {
      Future.microtask(() {
        if (!mounted) return;
        ref.read(navIndexProvider.notifier).state = 4;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      });
    }

    return Form(
      key: _formKey,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _lastNameController,
                  validator: requiredValidator.call,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: AppStrings.lastName,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.paddingS),
              Expanded(
                child: TextFormField(
                  controller: _firstNameController,
                  validator: requiredValidator.call,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: AppStrings.firstName,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.paddingM),

          TextFormField(
            controller: _emailController,
            validator: emailValidator.call,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: AppStrings.email,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingM),

          TextFormField(
            controller: _usernameController,
            validator: requiredValidator.call,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText: AppStrings.username,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingM),

          TextFormField(
            controller: _passwordController,
            obscureText: _obscureText,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText: AppStrings.password,
              suffixIcon: GestureDetector(
                onTap: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
                child: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingM),

          TextFormField(
            controller: _confirmPasswordController,
            obscureText: _obscureText,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return AppStrings.fieldRequired;
              }
              if (value != _passwordController.text) {
                return AppStrings.passwordsDoNotMatch;
              }
              return null;
            },
            decoration: InputDecoration(
              hintText: AppStrings.confirmPassword,
              suffixIcon: GestureDetector(
                onTap: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
                child: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingXL),

          ElevatedButton(
            onPressed: state.isLoading
                ? null
                : () {
                    if (_formKey.currentState!.validate()) {
                      controller.signUp(
                        _emailController.text.trim(),
                        _passwordController.text.trim(),
                        _firstNameController.text.trim(),
                        _lastNameController.text.trim(),
                        _usernameController.text.trim(),
                      );
                    }
                  },
            child: state.isLoading
                ? const CircularProgressIndicator(
                    color: AppColors.surface,
                  )
                : Text(AppStrings.signUp),
          ),

          if (state.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: AppDimensions.paddingM),
              child: Text(
                state.errorMessage!,
                style: TextStyle(color: AppColors.error),
              ),
            ),

          if (state.registerResponse != null)
            Padding(
              padding: const EdgeInsets.only(top: AppDimensions.paddingM),
              child: Text(
                state.registerResponse!.message,
                style: TextStyle(
                  color: state.registerResponse!.success
                      ? AppColors.success
                      : AppColors.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}