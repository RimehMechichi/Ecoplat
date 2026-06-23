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
  
  // Initialize controller in initState
  late TextEditingController _phoneController;
  bool _isLoading = false;
  bool _isDataLoaded = false;

  @override
  void initState() {
    super.initState();
    // Initialize controller first with empty value
    _phoneController = TextEditingController();
    
    // Load data after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserData();
    });
  }

  Future<void> _loadUserData() async {
    if (_isDataLoaded) return;
    
    setState(() => _isLoading = true);

    try {
      final authState = ref.read(signInControllerProvider);
      final user = authState.authResponse;

      if (user != null && user.userId > 0) {
        // Load user data
        await ref
            .read(userProfileControllerProvider.notifier)
            .loadUser(user.userId, user.token);

        final userState = ref.read(userProfileControllerProvider);
        final userData = userState.user;

        if (mounted && userData != null) {
          setState(() {
            _phoneController.text = userData.phone ?? '';
            _isDataLoaded = true;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isDataLoaded = true;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        SnackbarService.showError(
          context,
          'Error loading phone number: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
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
      final authState = ref.read(signInControllerProvider);
      final user = authState.authResponse;

      if (user == null) {
        throw Exception(AppStrings.userNotLoggedIn);
      }

      // TODO: Uncomment when updatePhone is implemented in the controller
      /*await ref.read(userProfileControllerProvider.notifier).updatePhone(
        userId: user.userId,
        token: user.token,
        phone: _phoneController.text.trim(),
      );*/

      if (mounted) {
        final state = ref.read(userProfileControllerProvider);
        if (state.error != null) {
          SnackbarService.showError(context, state.error!);
        } else {
          SnackbarService.showSuccess(context, AppStrings.phoneUpdated);
          
          // Refresh user data after update
          await ref
              .read(userProfileControllerProvider.notifier)
              .loadUser(user.userId, user.token);
          
          if (mounted) {
            Navigator.pop(context);
          }
        }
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
    final userState = ref.watch(userProfileControllerProvider);
    
    // Show loading state while data is being loaded
    if (_isLoading || (!_isDataLoaded && userState.isLoading)) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            AppStrings.changePhoneNumber,
            style: AppTextStyles.headline5,
          ),
          centerTitle: true,
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.currentPhoneNumber,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppDimensions.paddingS),
              Container(
                padding: const EdgeInsets.all(AppDimensions.paddingM),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  border: Border.all(
                    color: AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.phone,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                    const SizedBox(width: AppDimensions.paddingS),
                    Text(
                      _phoneController.text.isEmpty 
                          ? 'No phone number set' 
                          : _phoneController.text,
                      style: AppTextStyles.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.paddingL),
              Text(
                AppStrings.newPhoneNumber,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimensions.paddingS),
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
                isLoading: _isLoading || userState.isLoading,
                icon: Icons.phone,
              ),
            ],
          ),
        ),
      ),
    );
  }
}