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
  String? _selectedAddress;
  double? _selectedLatitude;
  double? _selectedLongitude;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _emailController = TextEditingController();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserData();
    });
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
            _firstNameController.text = userData.firstName ?? '';
            _lastNameController.text = userData.lastName ?? '';
            _emailController.text = userData.email ?? '';
            
            // Load location from User model
            if (userData.hasLocation) {
              _selectedLatitude = userData.latitude;
              _selectedLongitude = userData.longitude;
              
              // Try to get address from coordinates
              _getAddressFromCoordinates(
                userData.latitude!,
                userData.longitude!,
              );
            }
            
            _isDataLoaded = true;
            _isLoading = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          SnackbarService.showError(
            context,
            'Error loading profile: $e',
          );
        }
      }
    } else {
      setState(() {
        _isDataLoaded = true;
      });
    }
  }

  Future<void> _getAddressFromCoordinates(double lat, double lng) async {
    try {
      final locationService = LocationService();
      final result = await locationService.getAddressFromLatLng(lat, lng);
      
      if (mounted) {
        setState(() {
          // Extract the address string from the map
          if (result is Map<String, String>) {
            _selectedAddress = result['address'] ?? result['display_name'] ?? 
                '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
          } else if (result is String) {
            _selectedAddress = result;
          } else {
            _selectedAddress = '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
          }
        });
      }
    } catch (e) {
      // If we can't get address, just show coordinates
      if (mounted) {
        setState(() {
          _selectedAddress = '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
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

      if (user == null) {
        throw Exception(AppStrings.userNotLoggedIn);
      }

      await ref.read(userProfileControllerProvider.notifier).updateUser(
        userId: user.userId,
        token: user.token,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
      );

      if (mounted) {
        final state = ref.read(userProfileControllerProvider);
        if (state.error != null) {
          SnackbarService.showError(context, state.error!);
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

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProfileControllerProvider);
    
    if (_isLoading || (!_isDataLoaded && userState.isLoading)) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            AppStrings.editProfile,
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
          AppStrings.editProfile,
          style: AppTextStyles.headline5,
        ),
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
              Text(
                AppStrings.personalInfo,
                style: AppTextStyles.headline6,
              ),
              const SizedBox(height: AppDimensions.paddingL),
              
              CustomTextField(
                controller: _firstNameController,
                label: AppStrings.firstName,
                hint: AppStrings.enterFirstName,
                validator: (value) =>
                    value == null || value.isEmpty ? AppStrings.firstNameRequired : null,
              ),
              const SizedBox(height: AppDimensions.paddingM),
              
              CustomTextField(
                controller: _lastNameController,
                label: AppStrings.lastName,
                hint: AppStrings.enterLastName,
                validator: (value) =>
                    value == null || value.isEmpty ? AppStrings.lastNameRequired : null,
              ),
              const SizedBox(height: AppDimensions.paddingM),
              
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
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return AppStrings.invalidEmail;
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: AppDimensions.paddingL),
              
              Text(
                AppStrings.address,
                style: AppTextStyles.headline6,
              ),
              const SizedBox(height: AppDimensions.paddingS),
              
              InkWell(
                onTap: _selectAddress,
                borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                child: Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingM),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _selectedAddress != null 
                          ? AppColors.primary 
                          : AppColors.border,
                      width: 2,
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
                    padding: const EdgeInsets.only(top: AppDimensions.paddingXS),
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
            ],
          ),
        ),
      ),
    );
  }
}