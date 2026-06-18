import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final authState = ref.read(signInControllerProvider);
    final user = authState.authResponse;
    
    final displayName = user?.userDisplayName ?? '';
    final nameParts = displayName.split(' ');
    
    _firstNameController = TextEditingController(
      text: nameParts.isNotEmpty ? nameParts.first : '',
    );
    _lastNameController = TextEditingController(
      text: nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '',
    );
    _emailController = TextEditingController(
      text: user?.userEmail ?? '',
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authState = ref.read(signInControllerProvider);
      final user = authState.authResponse;
      
      if (user == null) {
        throw Exception(AppStrings.userNotLoggedIn);
      }

      // TODO: Implement API call
      // await ref.read(userProfileControllerProvider.notifier).updateUser(
      //   userId: user.userId,
      //   token: user.token,
      //   firstName: _firstNameController.text.trim(),
      //   lastName: _lastNameController.text.trim(),
      // );

      if (mounted) {
        SnackbarService.showSuccess(context, AppStrings.profileUpdated);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        SnackbarService.showError(
          context,
          '${AppStrings.errorUpdatingProfile}: $e',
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
          AppStrings.editProfile,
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
                controller: _firstNameController,
                label: AppStrings.firstName,
                hint: AppStrings.enterFirstName,
                validator: (value) => 
                    value == null || value.isEmpty ? AppStrings.fieldRequired : null,
              ),
              const SizedBox(height: AppDimensions.paddingM),
              CustomTextField(
                controller: _lastNameController,
                label: AppStrings.lastName,
                hint: AppStrings.enterLastName,
                validator: (value) => 
                    value == null || value.isEmpty ? AppStrings.fieldRequired : null,
              ),
              const SizedBox(height: AppDimensions.paddingM),
              CustomTextField(
                controller: _emailController,
                label: AppStrings.email,
                hint: AppStrings.enterEmail,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppStrings.fieldRequired;
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return AppStrings.invalidEmail;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppDimensions.paddingL),
              CustomButton(
                text: AppStrings.save,
                onPressed: _saveProfile,
                isLoading: _isLoading,
                icon: Icons.save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}