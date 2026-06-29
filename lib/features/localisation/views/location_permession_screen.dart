import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:ecoplat/core/core.dart';
import 'package:ecoplat/features/Welcome_main/client_nav_bar.dart';
import 'package:ecoplat/core/constants/auth_local_storage.dart';

class LocationPermissionScreen extends StatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  _LocationPermissionScreenState createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen> {
  bool _isLoading = false;
  bool _isGeocoding = false;
  String _statusMessage = '';
  Position? _currentPosition;
  LatLng? _selectedLocation;       // 🆕 الموقع المختار من الـ map
  String? _selectedAddress;        // 🆕 العنوان من reverse geocoding
  final MapController _mapController = MapController();

  // 🆕 Reverse geocoding
  Future<void> _getAddressFromLatLng(LatLng point) async {
    setState(() => _isGeocoding = true);
    try {
      final placemarks = await placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final parts = [
          place.street,
          place.subLocality,
          place.locality,
          place.administrativeArea,
          place.country,
        ].where((p) => p != null && p.isNotEmpty).toList();

        setState(() {
          _selectedAddress = parts.join(', ');
        });
      }
    } catch (e) {
      logger.e("Geocoding error: $e");
      setState(() {
        _selectedAddress = '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
      });
    } finally {
      setState(() => _isGeocoding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [

            // ── MAP ──
            if (_selectedLocation != null)
              Expanded(
                flex: 5,
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: _selectedLocation!,
                        initialZoom: 15.0,
                        // 🆕 user taps on map → move marker
                        onTap: (tapPosition, point) async {
                          setState(() => _selectedLocation = point);
                          await _getAddressFromLatLng(point);
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.ecoplat.app',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _selectedLocation!,
                              width: 50,
                              height: 60,
                              child: GestureDetector(
                                // 🆕 drag marker
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.primary
                                                .withValues(alpha: 0.4),
                                            blurRadius: 8,
                                            spreadRadius: 2,
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.person_pin,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_drop_down,
                                      color: AppColors.primary,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // 🆕 hint tap to move
                    Positioned(
                      top: 12,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.touch_app,
                                  size: 16, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Text(
                                'Appuyez pour ajuster votre position',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // 🆕 recenter button
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: FloatingActionButton.small(
                        heroTag: 'recenter',
                        backgroundColor: Colors.white,
                        onPressed: () {
                          if (_currentPosition != null) {
                            final pos = LatLng(
                              _currentPosition!.latitude,
                              _currentPosition!.longitude,
                            );
                            _mapController.move(pos, 15.0);
                            setState(() => _selectedLocation = pos);
                            _getAddressFromLatLng(pos);
                          }
                        },
                        child: Icon(Icons.my_location,
                            color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),

            // ── BOTTOM PANEL ──
            Expanded(
              flex: _selectedLocation != null ? 3 : 5,
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingXL),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    if (_selectedLocation == null) ...[
                      Icon(
                        Icons.location_on,
                        size: AppDimensions.iconXL * 2,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: AppDimensions.paddingL),
                      Text(
                        AppStrings.locationPermissionRequired,
                        style: AppTextStyles.headline5.copyWith(
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppDimensions.paddingM),
                      Text(
                        AppStrings.locationPermissionDescription,
                        style: AppTextStyles.bodyMedium.copyWith(height: 1.5),
                        textAlign: TextAlign.center,
                      ),
                    ] else ...[

                      // 🆕 Address card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppDimensions.paddingM),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.location_on,
                                color: AppColors.primary, size: 22),
                            const SizedBox(width: AppDimensions.paddingS),
                            Expanded(
                              child: _isGeocoding
                                  ? Row(
                                      children: [
                                        SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Récupération de l\'adresse...',
                                          style: AppTextStyles.bodySmall,
                                        ),
                                      ],
                                    )
                                  : Text(
                                      _selectedAddress ?? 'Adresse inconnue',
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppDimensions.paddingM),

                      Text(
                        'Vous pouvez appuyer sur la carte pour ajuster votre position.',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],

                    if (_statusMessage.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(
                            top: AppDimensions.paddingM),
                        child: Text(
                          _statusMessage,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),

                    const SizedBox(height: AppDimensions.paddingL),

                    if (_isLoading)
                      const LoadingWidget()
                    else if (_selectedLocation != null)
                      CustomButton(
                        text: 'Confirmer ma position',
                        onPressed: _confirmLocation,
                        icon: Icons.check_circle_outline,
                      )
                    else
                      CustomButton(
                        text: AppStrings.continueText,
                        onPressed: _requestLocationPermission,
                        icon: Icons.location_on,
                      ),

                    const SizedBox(height: AppDimensions.paddingM),

                    if (_selectedLocation == null)
                      TextButton(
                        onPressed: _isLoading
                            ? null
                            : () => _goToMainScreen(
                                  snackMessage: AppStrings.locationSkipped,
                                ),
                        child: Text(
                          AppStrings.skipForNow,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🆕 save selected location and go
  Future<void> _confirmLocation() async {
    if (_selectedLocation == null) return;
    await AuthLocalStorage.saveLocationUser(
      _selectedLocation!.latitude,
      _selectedLocation!.longitude,
    );
    _goToMainScreen();
  }

  void _goToMainScreen({String? snackMessage}) {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainScreen()),
    );
    if (snackMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) SnackbarService.showInfo(context, snackMessage);
      });
    }
  }

  Future<void> _requestLocationPermission() async {
    setState(() {
      _isLoading = true;
      _statusMessage = '';
    });
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _goToMainScreen(snackMessage: AppStrings.locationServiceDisabled);
        setState(() => _isLoading = false);
        return;
      }

      LocationPermission permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _goToMainScreen(
              snackMessage: AppStrings.locationPermissionDeniedMessage);
          setState(() => _isLoading = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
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
            final newPerm = await Geolocator.checkPermission();
            if (newPerm == LocationPermission.whileInUse ||
                newPerm == LocationPermission.always) {
              await _getCurrentLocation();
            } else {
              _goToMainScreen(
                  snackMessage: AppStrings.locationPermissionDeniedMessage);
            }
          } else {
            _goToMainScreen(
                snackMessage: AppStrings.locationPermissionDeniedMessage);
          }
        }
        setState(() => _isLoading = false);
        return;
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        await _getCurrentLocation();
      }
    } catch (e) {
      logger.e("Location permission error: $e");
      if (mounted) _goToMainScreen(snackMessage: AppStrings.errorGettingLocation);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      setState(() => _statusMessage = AppStrings.gettingLocation);

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      final point = LatLng(position.latitude, position.longitude);

      setState(() {
        _currentPosition = position;
        _selectedLocation = point;
        _statusMessage = '';
      });

      // 🆕 get address directly
      await _getAddressFromLatLng(point);

    } catch (e) {
      logger.e("Error getting location: $e");
      if (mounted) _goToMainScreen(snackMessage: AppStrings.errorGettingLocation);
    }
  }
}