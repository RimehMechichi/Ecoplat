import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';
import 'package:ecoplat/features/localisation/views/address_picker_screen.dart';
import '../../../../services/location_service.dart';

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
  bool _isDataLoaded = false;

  // ── Current (editable) values ─────────────────────────────────────────────
  String? _selectedAddress;
  double? _selectedLatitude;
  double? _selectedLongitude;

  // ── Original (saved on server) values ─────────────────────────────────────
  String _originalFirstName = '';
  String _originalLastName = '';
  String _originalEmail = '';
  String _originalAddress = '';

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _emailController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) => _loadUserData());
  }

  Future<void> _loadUserData() async {
    if (_isDataLoaded) return;

    final authState = ref.read(signInControllerProvider);
    final user = authState.authResponse;

    if (user != null && user.userId > 0) {
      setState(() => _isLoading = true);

      try {
        await ref
            .read(userProfileControllerProvider.notifier)
            .loadUser(user.userId, user.token);

        final userState = ref.read(userProfileControllerProvider);
        final userData = userState.user;

        if (mounted && userData != null) {
          setState(() {
            // ── Fill editable fields ─────────────────────────────────────
            _firstNameController.text = userData.firstName;
            _lastNameController.text = userData.lastName;
            _emailController.text = userData.email;

            // ── Save originals for comparison ────────────────────────────
            _originalFirstName = userData.firstName;
            _originalLastName = userData.lastName;
            _originalEmail = userData.email;

            if (userData.hasLocation) {
              _selectedLatitude = userData.latitude;
              _selectedLongitude = userData.longitude;
              _getAddressFromCoordinates(
                userData.latitude!,
                userData.longitude!,
                isOriginal: true,
              );
            }

            _isDataLoaded = true;
            _isLoading = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          SnackbarService.showError(context, 'Error loading profile: $e');
        }
      }
    } else {
      setState(() => _isDataLoaded = true);
    }
  }

  Future<void> _getAddressFromCoordinates(
    double lat,
    double lng, {
    bool isOriginal = false,
  }) async {
    try {
      final locationService = LocationService();
      final dynamic result = await locationService.getAddressFromLatLng(
        lat,
        lng,
      );

      if (mounted) {
        final String address;
        if (result is String && result.isNotEmpty) {
          address = result;
        } else if (result is Map && result.isNotEmpty) {
          address =
              (result['address'] ??
                      result['display_name'] ??
                      '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}')
                  as String;
        } else {
          address = '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
        }

        setState(() {
          _selectedAddress = address;
          if (isOriginal) _originalAddress = address;
        });
      }
    } catch (e) {
      if (mounted) {
        final String coords =
            '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
        setState(() {
          _selectedAddress = coords;
          if (isOriginal) _originalAddress = coords;
        });
      }
    }
  }

  Future<void> _selectAddress() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddressPickerScreen(
          initialLatitude: _selectedLatitude,
          initialLongitude: _selectedLongitude,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _selectedAddress = result['address'];
        _selectedLatitude = result['latitude'];
        _selectedLongitude = result['longitude'];
      });
    }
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

      if (user == null) throw Exception(AppStrings.userNotLoggedIn);

      await ref
          .read(userProfileControllerProvider.notifier)
          .updateUser(
            userId: user.userId,
            token: user.token,
            firstName: _firstNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
            latitude: _selectedLatitude,
            longitude: _selectedLongitude,
          );

      if (mounted) {
        final updatedState = ref.read(userProfileControllerProvider);
        if (updatedState.error != null) {
          SnackbarService.showError(context, updatedState.error!);
        } else {
          SnackbarService.showSuccess(context, AppStrings.profileUpdated);
          Navigator.pop(context);
        }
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

  // ── Helpers ────────────────────────────────────────────────────────────────

  bool get _firstNameChanged =>
      _firstNameController.text.trim() != _originalFirstName;
  bool get _lastNameChanged =>
      _lastNameController.text.trim() != _originalLastName;
  bool get _addressChanged => _selectedAddress != _originalAddress;

  Widget _buildOriginalLabel(String originalValue) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, left: 4, bottom: 2),
      child: Row(
        children: [
          Icon(Icons.history, size: 12, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            'Current: ${originalValue.isEmpty ? '—' : originalValue}',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChangedBadge() {
    return Container(
      margin: const EdgeInsets.only(top: 4, left: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.edit, size: 10, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            'Changed',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.primary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProfileControllerProvider);

    if (_isLoading || (!_isDataLoaded && userState.isLoading)) {
      return Scaffold(
        appBar: AppBar(
          title: Text(AppStrings.editProfile, style: AppTextStyles.headline5),
          centerTitle: true,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.editProfile, style: AppTextStyles.headline5),
        centerTitle: true,
        actions: [
          if (userState.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(right: 16.0),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.personalInfo, style: AppTextStyles.headline6),
              const SizedBox(height: AppDimensions.paddingL),

              // ── First name ───────────────────────────────────────────────
              CustomTextField(
                controller: _firstNameController,
                label: AppStrings.firstName,
                hint: AppStrings.enterFirstName,
                onChanged: (_) => setState(() {}),
                validator: (value) => value == null || value.isEmpty
                    ? AppStrings.firstNameRequired
                    : null,
              ),
              Row(
                children: [
                  _buildOriginalLabel(_originalFirstName),
                  if (_firstNameChanged) ...[
                    const SizedBox(width: 8),
                    _buildChangedBadge(),
                  ],
                ],
              ),
              const SizedBox(height: AppDimensions.paddingM),

              // ── Last name ────────────────────────────────────────────────
              CustomTextField(
                controller: _lastNameController,
                label: AppStrings.lastName,
                hint: AppStrings.enterLastName,
                onChanged: (_) => setState(() {}),
                validator: (value) => value == null || value.isEmpty
                    ? AppStrings.lastNameRequired
                    : null,
              ),
              Row(
                children: [
                  _buildOriginalLabel(_originalLastName),
                  if (_lastNameChanged) ...[
                    const SizedBox(width: 8),
                    _buildChangedBadge(),
                  ],
                ],
              ),
              const SizedBox(height: AppDimensions.paddingM),

              // ── Email (read-only) ────────────────────────────────────────
              CustomTextField(
                controller: _emailController,
                label: AppStrings.email,
                hint: AppStrings.enterEmail,
                keyboardType: TextInputType.emailAddress,
                enabled: false,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppStrings.fieldRequired;
                  }
                  if (!RegExp(
                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                  ).hasMatch(value)) {
                    return AppStrings.invalidEmail;
                  }
                  return null;
                },
              ),
              _buildOriginalLabel(_originalEmail),
              const SizedBox(height: AppDimensions.paddingL),

              // ── Address ──────────────────────────────────────────────────
              Text(AppStrings.address, style: AppTextStyles.headline6),
              const SizedBox(height: AppDimensions.paddingS),

              // ✅ Show original address before the picker
              if (_originalAddress.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: AppDimensions.paddingS),
                  padding: const EdgeInsets.all(AppDimensions.paddingS),
                  decoration: BoxDecoration(
                    color: AppColors.textSecondary.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.history,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Current: $_originalAddress',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              InkWell(
                onTap: _selectAddress,
                borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                child: Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingM),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _addressChanged
                          ? AppColors.primary
                          : _selectedAddress != null
                          ? AppColors.border
                          : AppColors.border,
                      width: _addressChanged ? 2 : 1.5,
                    ),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _selectedAddress != null
                            ? Icons.location_on
                            : Icons.add_location,
                        color: _selectedAddress != null
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppDimensions.paddingS),
                      Expanded(
                        child: Text(
                          _selectedAddress ?? AppStrings.selectAddress,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: _selectedAddress != null
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: AppColors.textSecondary,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),

              if (_addressChanged) ...[
                const SizedBox(height: 4),
                _buildChangedBadge(),
              ],

              if (_selectedAddress != null) ...[
                const SizedBox(height: AppDimensions.paddingS),
                Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                      size: 16,
                    ),
                    const SizedBox(width: AppDimensions.paddingXS),
                    Expanded(
                      child: Text(
                        AppStrings.addressSelected,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_selectedLatitude != null && _selectedLongitude != null)
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppDimensions.paddingXS,
                    ),
                    child: Text(
                      '📍 ${_selectedLatitude!.toStringAsFixed(6)}, ${_selectedLongitude!.toStringAsFixed(6)}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],

              const SizedBox(height: AppDimensions.paddingL),

              CustomButton(
                text: AppStrings.save,
                onPressed: _saveProfile,
                isLoading: _isLoading || userState.isLoading,
                icon: Icons.save,
              ),

              const SizedBox(height: AppDimensions.paddingXL),
            ],
          ),
        ),
      ),
    );
  }
}
