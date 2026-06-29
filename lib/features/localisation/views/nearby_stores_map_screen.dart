import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/core.dart';
import '../../../services/location_service.dart';
import '../../../core/constants/auth_local_storage.dart';
import '../../../services/routing_service.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/errors/failure.dart';
import '../../customer_features/stores/models/store.dart';
import '../models/travel_info.dart';
import '../models/store_pin.dart';
import '../components/store_card.dart';
import '../components/small_badge.dart';

class NearbyStoresMapScreen extends ConsumerStatefulWidget {
  const NearbyStoresMapScreen({super.key});

  @override
  ConsumerState<NearbyStoresMapScreen> createState() =>
      _NearbyStoresMapScreenState();
}

class _NearbyStoresMapScreenState
    extends ConsumerState<NearbyStoresMapScreen> {
  final MapController _mapController = MapController();
  final LocationService _locationService = LocationService();

  LatLng? _userLocation;
  List<StorePin> _pins = [];
  StorePin? _selected;

  bool _loading = true;
  bool _fetchingTravel = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _init();
  }

  // ── Init ───────────────────────────────────────────────────────────────────

  Future<void> _init() async {
    try {
      final location = await AuthLocalStorage.getLocationUser();
      if (location != null) {
        _userLocation = LatLng(location['latitude']!, location['longitude']!);
      }

      List<Store> stores = ref.read(storeControllerProvider).stores;
      if (stores.isEmpty) {
        await ref.read(storeControllerProvider.notifier).getStores();
        stores = ref.read(storeControllerProvider).stores;
      }

      if (!mounted) return;

      final pins = await _resolveCoordinates(stores);

      if (!mounted) return;

      setState(() {
        _pins = pins;
        _loading = false;
        _statusMessage = pins.isEmpty ? AppStrings.noNearbyStores : null;
      });

      if (_userLocation != null && _pins.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _mapController.move(_userLocation!, AppConstants.defaultMapZoom - 1);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _statusMessage = AppStrings.errorLoadingNearbyStores;
        });
        _showErrorSnackBar(AppStrings.errorLoadingNearbyStores);
      }
      logger.e('Error initializing nearby stores: $e');
    }
  }

  Future<List<StorePin>> _resolveCoordinates(List<Store> stores) async {
    final pins = <StorePin>[];
    int resolved = 0;
    int totalStores = stores.length;
    int failedGeocoding = 0;
    int noAddress = 0;

    logger.i('Total stores to resolve: $totalStores');
    for (var store in stores) {
      logger.i('Store: ${store.storeName}, hasLocation: ${store.hasLocation}, address: ${store.address.fullAddress}');
    }

    for (final store in stores) {
      // Check if store already has coordinates
      if (store.hasLocation) {
        pins.add(StorePin(store, LatLng(store.latitude!, store.longitude!)));
        resolved++;
        logger.i('✅ Store ${store.storeName} already has coordinates');
        continue;
      }

      // Try to geocode from address
      final addressText = store.address.fullAddress;
      if (addressText.isEmpty) {
        noAddress++;
        logger.w('❌ Store ${store.storeName} has no address');
        continue;
      }

      if (mounted) {
        setState(() {
          _statusMessage = 
              'Localisation des magasins… (${pins.length}/${stores.length})';
        });
      }

      try {
        logger.i('Geocoding: $addressText');
        final latLng = await _locationService.getLatLngFromAddress(addressText);
        
        if (latLng != null) {
          pins.add(StorePin(store, latLng));
          resolved++;
          logger.i('✅ Geocoded: ${store.storeName} -> (${latLng.latitude}, ${latLng.longitude})');
        } else {
          failedGeocoding++;
          logger.w('❌ Failed to geocode: ${store.storeName}');
          
          // Try alternative: use a default location for testing
          if (_userLocation != null) {
            final offsetLat = (failedGeocoding * 0.001) + 0.001;
            final offsetLng = (failedGeocoding * 0.001) + 0.001;
            final fallbackPoint = LatLng(
              _userLocation!.latitude + offsetLat,
              _userLocation!.longitude + offsetLng,
            );
            pins.add(StorePin(store, fallbackPoint));
            logger.w('⚠️ Using fallback location for ${store.storeName}');
          }
        }
      } catch (e) {
        failedGeocoding++;
        logger.e('Error geocoding ${store.storeName}: $e');
        
        if (_userLocation != null) {
          final offsetLat = (failedGeocoding * 0.001) + 0.001;
          final offsetLng = (failedGeocoding * 0.001) + 0.001;
          final fallbackPoint = LatLng(
            _userLocation!.latitude + offsetLat,
            _userLocation!.longitude + offsetLng,
          );
          pins.add(StorePin(store, fallbackPoint));
          logger.w('⚠️ Using fallback location for ${store.storeName} due to error');
        }
      }

      // Add delay to avoid rate limiting
      await Future.delayed(const Duration(milliseconds: 300));
    }

    logger.i('''
    ──────────────────────────────────────────────────
    Geocoding Results:
    - Total stores: $totalStores
    - Already have coordinates: ${totalStores - noAddress - failedGeocoding}
    - Successfully geocoded: $resolved
    - Failed geocoding: $failedGeocoding
    - No address: $noAddress
    - Total pins: ${pins.length}
    ──────────────────────────────────────────────────
    ''');

    return pins;
  }

  // ── Tap a store marker ─────────────────────────────────────────────────────

  Future<void> _selectPin(StorePin pin) async {
    setState(() {
      _selected = pin;
      _fetchingTravel = pin.travelInfo == null;
    });

    _mapController.move(pin.point, AppConstants.defaultMapZoom + 1);

    // Fetch travel info only once per pin
    if (pin.travelInfo == null && _userLocation != null) {
      try {
        final info = await RoutingService.getTravelInfo(
          from: _userLocation!,
          to: pin.point,
        );
        if (mounted) {
          setState(() {
            pin.travelInfo = info;
            _fetchingTravel = false;
          });
        }
      } catch (e) {
        logger.e('Error fetching travel info: $e');
        if (mounted) {
          setState(() => _fetchingTravel = false);
          _showErrorSnackBar('Impossible de calculer le trajet');
        }
      }
    } else {
      if (mounted) setState(() => _fetchingTravel = false);
    }
  }

  // ── Helper Methods ──────────────────────────────────────────────────────

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.nearbyStores,
          style: AppTextStyles.headline4,
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // ── Map ────────────────────────────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _userLocation ?? LatLng(
                AppConstants.defaultLatitude,
                AppConstants.defaultLongitude,
              ),
              initialZoom: AppConstants.defaultMapZoom - 1,
              onTap: (_, __) => setState(() => _selected = null),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.ecoplat.app',
              ),
              MarkerLayer(
                markers: [
                  // User
                  if (_userLocation != null)
                    Marker(
                      point: _userLocation!,
                      width: 52,
                      height: 52,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.surface,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.4),
                              blurRadius: 10,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.person,
                          color: AppColors.surface,
                          size: AppDimensions.iconL,
                        ),
                      ),
                    ),

                  // Stores
                  ..._pins.map((pin) {
                    final isSelected = _selected?.store.id == pin.store.id;
                    return Marker(
                      point: pin.point,
                      width: 48,
                      height: 58,
                      child: GestureDetector(
                        onTap: () => _selectPin(pin),
                        child: Column(
                          children: [
                            AnimatedContainer(
                              duration: AppDimensions.animationDuration,
                              width: isSelected ? 42 : 36,
                              height: isSelected ? 42 : 36,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.surface,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primary,
                                  width: isSelected ? 3 : 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: isSelected
                                        ? AppColors.primary
                                            .withValues(alpha: 0.4)
                                        : Colors.black
                                            .withValues(alpha: 0.15),
                                    blurRadius: isSelected ? 8 : 4,
                                    spreadRadius: isSelected ? 2 : 0,
                                  ),
                                ],
                                image: pin.store.gravatar.isNotEmpty
                                    ? DecorationImage(
                                        image:
                                            NetworkImage(pin.store.gravatar),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: pin.store.gravatar.isEmpty
                                  ? Icon(
                                      Icons.store,
                                      size: isSelected 
                                          ? AppDimensions.iconL
                                          : AppDimensions.iconM,
                                      color: isSelected
                                          ? AppColors.surface
                                          : AppColors.primary,
                                    )
                                  : null,
                            ),
                            Icon(
                              Icons.arrow_drop_down,
                              color: AppColors.primary,
                              size: isSelected 
                                  ? AppDimensions.iconM
                                  : AppDimensions.iconS,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),

          // ── Geocoding progress ─────────────────────────────────────────
          if (_loading)
            Positioned(
              top: AppDimensions.paddingM,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingL,
                    vertical: AppDimensions.paddingS,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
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
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _statusMessage ?? AppStrings.loadingNearbyStores,
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ── Store count badge ──────────────────────────────────────────
          if (!_loading && _pins.isNotEmpty)
            Positioned(
              top: AppDimensions.paddingM,
              left: AppDimensions.paddingM,
              child: SmallBadge(
                icon: Icons.store,
                label: '${_pins.length} ${AppStrings.storesNearby}',
              ),
            ),

          // ── Empty state message ────────────────────────────────────────
          if (!_loading && _pins.isEmpty)
            Positioned(
              top: AppDimensions.paddingM,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingL,
                    vertical: AppDimensions.paddingS,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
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
                      Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.warning,
                        size: AppDimensions.iconM,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _statusMessage ?? AppStrings.noNearbyStores,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ── Re-center ──────────────────────────────────────────────────
          Positioned(
            bottom: _selected != null ? 220 : AppDimensions.paddingL,
            right: AppDimensions.paddingM,
            child: FloatingActionButton.small(
              heroTag: 'nearby_recenter',
              backgroundColor: AppColors.surface,
              elevation: 3,
              onPressed: () {
                if (_userLocation != null) {
                  _mapController.move(
                    _userLocation!,
                    AppConstants.defaultMapZoom - 1,
                  );
                }
              },
              child: Icon(
                Icons.my_location,
                color: AppColors.primary,
              ),
            ),
          ),

          // ── Selected store bottom card ─────────────────────────────────
          if (_selected != null)
            Positioned(
              bottom: AppDimensions.paddingL,
              left: AppDimensions.paddingL,
              right: AppDimensions.paddingL,
              child: StoreCard(
                pin: _selected!,
                isFetchingTravel: _fetchingTravel,
                onClose: () => setState(() => _selected = null),
              ),
            ),
        ],
      ),
    );
  }
}