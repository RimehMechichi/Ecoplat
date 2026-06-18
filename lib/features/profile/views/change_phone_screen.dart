// lib/features/profile/views/change_phone_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';

class ChangePhoneScreen extends ConsumerStatefulWidget {
  const ChangePhoneScreen({super.key});

  @override
  ConsumerState<ChangePhoneScreen> createState() => _ChangePhoneScreenState();
}

class _ChangePhoneScreenState extends ConsumerState<ChangePhoneScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _phoneController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final authState = ref.read(signInControllerProvider);
    // TODO: Get phone from user profile
    _phoneController = TextEditingController(text: '');
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _savePhone() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // TODO: Implement phone update API call
      // await ref.read(userProfileControllerProvider.notifier).updatePhone(
      //   phone: _phoneController.text,
      // );

      await Future.delayed(const Duration(seconds: 1)); // Simulate API call

      if (mounted) {
        SnackbarService.showSuccess(context, AppStrings.phoneUpdated);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        SnackbarService.showError(
          context,
          '${AppStrings.errorUpdatingPhone}: $e',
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
          AppStrings.changePhoneNumber,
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
                controller: _phoneController,
                label: AppStrings.phoneNumber,
                hint: AppStrings.enterPhoneNumber,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppStrings.fieldRequired;
                  }
                  if (value.length < 8) {
                    return AppStrings.invalidPhone;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppDimensions.paddingL),
              CustomButton(
                text: AppStrings.save,
                onPressed: _savePhone,
                isLoading: _isLoading,
                icon: Icons.phone,
              ),
            ],
          ),
        ),
      ),
    );
  }
}