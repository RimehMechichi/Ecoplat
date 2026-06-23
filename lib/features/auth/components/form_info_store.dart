import '../views/sign_in_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../models/signup_form_vendor.dart';

class FormInfoStore extends ConsumerStatefulWidget {
  const FormInfoStore({super.key});

  @override
  ConsumerState<FormInfoStore> createState() => _FormInfoStoreState();
}

class _FormInfoStoreState extends ConsumerState<FormInfoStore> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _storeNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscureText = true;
  late SignupVendorForm vendorForm;

  @override
  void initState() {
    super.initState();
    vendorForm = SignupVendorForm.empty();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _storeNameController.dispose();
    _phoneController.dispose();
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
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const SignInScreen()),
        );
      });
    }

    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _storeNameController,
            validator: requiredValidator.call,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              hintText: AppStrings.storeNameLabel,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingM),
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
              hintText: AppStrings.storeEmailLabel,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingM),
          TextFormField(
            controller: _phoneController,
            validator: phoneNumberValidator.call,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: AppStrings.storePhoneLabel,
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
                      vendorForm.storeName = _storeNameController.text;
                      vendorForm.username = _usernameController.text;
                      vendorForm.firstName = _firstNameController.text;
                      vendorForm.lastName = _lastNameController.text;
                      vendorForm.email = _emailController.text;
                      vendorForm.password = _passwordController.text;
                      vendorForm.phone = _phoneController.text;

                      controller.signUpVendor(vendorForm);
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