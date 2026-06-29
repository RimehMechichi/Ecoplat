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
  bool _isDataLoaded = false;

  String _originalPhone = '';

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
    _phoneController.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadUserData());
  }

  Future<void> _loadUserData() async {
    if (_isDataLoaded) return;

    setState(() => _isLoading = true);

    try {
      final authState = ref.read(signInControllerProvider);
      final user = authState.authResponse;

      if (user != null && user.userId > 0) {
        await ref
            .read(userProfileControllerProvider.notifier)
            .loadUser(user.userId, user.token);

        final userData = ref.read(userProfileControllerProvider).user;

        // ✅ Debug — check what the API returns
        logger.d('📞 userData.phone = ${userData?.phone}');
        logger.d('📞 userData full = ${userData?.toJson()}');

        if (mounted && userData != null) {
          final phone = userData.phone ?? '';
          setState(() {
            _originalPhone = phone;
            // ✅ Pre-fill with current phone so user can see and edit it
            _phoneController.text = phone;
            _isDataLoaded = true;
          });
        }
      } else {
        if (mounted) setState(() => _isDataLoaded = true);
      }
    } catch (e) {
      if (mounted) {
        SnackbarService.showError(context, 'Error loading phone number: $e');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  bool get _phoneChanged => _phoneController.text.trim() != _originalPhone;

  Future<void> _savePhone() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authState = ref.read(signInControllerProvider);
      final user = authState.authResponse;

      if (user == null) throw Exception(AppStrings.userNotLoggedIn);

      await ref.read(userProfileControllerProvider.notifier).updatePhone(
            userId: user.userId,
            token: user.token,
            phone: _phoneController.text.trim(),
          );

      if (mounted) {
        final updatedState = ref.read(userProfileControllerProvider);
        if (updatedState.error != null) {
          SnackbarService.showError(context, updatedState.error!);
        } else {
          SnackbarService.showSuccess(context, AppStrings.phoneUpdated);
          Navigator.pop(context);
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

    if (_isLoading || (!_isDataLoaded && userState.isLoading)) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            AppStrings.changePhoneNumber,
            style: AppTextStyles.headline5,
          ),
          centerTitle: true,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.changePhoneNumber,
          style: AppTextStyles.headline5,
        ),
        centerTitle: true,
        actions: [
          if (userState.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(right: 16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Current phone (read-only) ───────────────────────────────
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
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.phone,
                        color: AppColors.textSecondary, size: 20),
                    const SizedBox(width: AppDimensions.paddingS),
                    // ✅ Always shows original from server
                    Text(
                      _originalPhone.isEmpty
                          ? 'No phone number set'
                          : _originalPhone,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: _originalPhone.isEmpty
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                        fontWeight: _originalPhone.isEmpty
                            ? FontWeight.normal
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.paddingL),

              // ── Edit field ──────────────────────────────────────────────
              Text(
                _originalPhone.isEmpty
                    ? 'Add phone number'
                    : AppStrings.newPhoneNumber,
                style: AppTextStyles.bodyMedium
                    .copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppDimensions.paddingS),

              CustomTextField(
                controller: _phoneController,
                label: AppStrings.phoneNumber,
                hint: _originalPhone.isEmpty
                    ? AppStrings.enterPhoneNumber
                    : 'Edit your phone number',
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

              // ✅ Live change indicator — only shows if user edited
              if (_phoneController.text.isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      _phoneChanged ? Icons.edit : Icons.check_circle,
                      size: 12,
                      color: _phoneChanged
                          ? AppColors.primary
                          : AppColors.success,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _phoneChanged
                          ? 'Will be saved as: ${_phoneController.text.trim()}'
                          : 'No changes made',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 11,
                        color: _phoneChanged
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: AppDimensions.paddingL),

              CustomButton(
                text: AppStrings.save,
                onPressed: _phoneChanged ? _savePhone : () {},
                isLoading: _isLoading || userState.isLoading,
                icon: Icons.phone,
              ),

              if (_phoneController.text.isNotEmpty && !_phoneChanged) ...[
                const SizedBox(height: AppDimensions.paddingS),
                Center(
                  child: Text(
                    'Edit the number above to save a new one',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}