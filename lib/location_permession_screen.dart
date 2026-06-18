import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:ecoplat/core/core.dart';
import 'package:ecoplat/features/Welcome_main/main_screen.dart';
import 'package:ecoplat/services/auth_local_storage.dart';

class LocationPermissionScreen extends StatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  _LocationPermissionScreenState createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen> {
  bool _isLoading = false;
  String _statusMessage = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingXL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.location_on,
                size: AppDimensions.iconXL * 2,
                color: AppColors.primary,
              ),
              const SizedBox(height: AppDimensions.paddingXXL),

              // Title
              Text(
                AppStrings.locationPermissionRequired,
                style: AppTextStyles.headline4.copyWith(
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.paddingL),

              Text(
                AppStrings.locationPermissionDescription,
                style: AppTextStyles.bodyMedium.copyWith(
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.paddingXXL),

              // Status message
              if (_statusMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppDimensions.paddingL),
                  child: Text(
                    _statusMessage,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              if (_isLoading)
                const LoadingWidget()
              else
                CustomButton(
                  text: AppStrings.continueText,
                  onPressed: _requestLocationPermission,
                  icon: Icons.location_on,
                ),

              const SizedBox(height: AppDimensions.paddingL),

              // Skip button
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        _goToMainScreen(
                          snackMessage: AppStrings.locationSkipped,
                        );
                      },
                child: Text(
                  AppStrings.skipForNow,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _goToMainScreen({String? snackMessage}) {
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainScreen()),
    );

    if (snackMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          SnackbarService.showInfo(context, snackMessage);
        }
      });
    }
  }

  Future<void> _requestLocationPermission() async {
    setState(() {
      _isLoading = true;
      _statusMessage = '';
    });

    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _goToMainScreen(
          snackMessage: AppStrings.locationServiceDisabled,
        );
        setState(() => _isLoading = false);
        return;
      }

      // Request permission
      LocationPermission permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        // Permission denied, try asking again
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _goToMainScreen(
            snackMessage: AppStrings.locationPermissionDeniedMessage,
          );
          setState(() => _isLoading = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // Permission permanently denied, guide user to settings
        if (mounted) {
          final result = await DialogService.showConfirmDialog(
            context,
            title: AppStrings.locationSettingsTitle,
            message: AppStrings.locationSettingsMessage,
            confirmText: AppStrings.openSettings,
            cancelText: AppStrings.skipForNow,
          );

          if (result == true) {
            await Geolocator.openAppSettings();
            // After returning from settings, check permission again
            final newPermission = await Geolocator.checkPermission();
            if (newPermission == LocationPermission.whileInUse ||
                newPermission == LocationPermission.always) {
              await _getCurrentLocation();
            } else {
              _goToMainScreen(
                snackMessage: AppStrings.locationPermissionDeniedMessage,
              );
            }
          } else {
            _goToMainScreen(
              snackMessage: AppStrings.locationPermissionDeniedMessage,
            );
          }
        }
        setState(() => _isLoading = false);
        return;
      }

      // Permission granted
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        await _getCurrentLocation();
      }
    } catch (e) {
      logger.e("Location permission error: $e");
      if (mounted) {
        _goToMainScreen(
          snackMessage: AppStrings.errorGettingLocation,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      setState(() {
        _statusMessage = AppStrings.gettingLocation;
      });

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      await AuthLocalStorage.saveLocationUser(
        position.latitude,
        position.longitude,
      );

      if (mounted) {
        _goToMainScreen();
        SnackbarService.showSuccess(context, AppStrings.locationSaved);
      }
    } catch (e) {
      logger.e("Error getting location: $e");
      if (mounted) {
        _goToMainScreen(
          snackMessage: AppStrings.errorGettingLocation,
        );
      }
    }
  }
}