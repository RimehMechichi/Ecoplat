import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:ecoplat/core/core.dart';
import 'package:ecoplat/features/customer_features/stores/models/store_address.dart';
import 'package:ecoplat/features/store_features/tab_navigator.dart';
import '../../../../services/location_service.dart';

class StoreProfileEditScreen extends ConsumerStatefulWidget {
  const StoreProfileEditScreen({super.key});

  @override
  ConsumerState<StoreProfileEditScreen> createState() =>
      _StoreProfileEditScreenState();
}

class _StoreProfileEditScreenState
    extends ConsumerState<StoreProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _street1Controller;
  late TextEditingController _street2Controller;
  late TextEditingController _cityController;
  late TextEditingController _zipController;
  late TextEditingController _stateController;
  late TextEditingController _countryController;

  final MapController _mapController = MapController();
  final LocationService _locationService = LocationService();
  final List<Marker> _markers = [];

  LatLng _mapCenter = const LatLng(36.7940, 10.1772);
  bool _mapReady = false; // true once GPS or store coords are resolved

  bool _isInit = true;

  @override
  void initState() {
    super.initState();
    _nameController     = TextEditingController();
    _phoneController    = TextEditingController();
    _street1Controller  = TextEditingController();
    _street2Controller  = TextEditingController();
    _cityController     = TextEditingController();
    _zipController      = TextEditingController();
    _stateController    = TextEditingController();
    _countryController  = TextEditingController(text: 'TN');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
      _isInit = false;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _street1Controller.dispose();
    _street2Controller.dispose();
    _cityController.dispose();
    _zipController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  // ── Data loading ───────────────────────────────────────────────────────────

  Future<void> _loadData() async {
    final authResponse = ref.read(signInControllerProvider).authResponse;
    if (authResponse == null) return;

    await ref
        .read(storeProfileControllerProvider.notifier)
        .loadStore(authResponse.userId);

    final store = ref.read(storeProfileControllerProvider).store;
    if (store != null && mounted) {
      _nameController.text    = store.storeName;
      _phoneController.text   = store.phone;
      _street1Controller.text = store.address.street1;
      _street2Controller.text = store.address.street2;
      _cityController.text    = store.address.city;
      _zipController.text     = store.address.zip;
      _stateController.text   = store.address.state;
      _countryController.text = store.address.country;

      // If the store already has saved coordinates, center on those.
      // Otherwise fall back to the device's current GPS position.
      if (store.address.hasCoordinates) {
        _initMapAt(LatLng(store.address.latitude!, store.address.longitude!));
      } else {
        await _centerOnGps();
      }

      setState(() {});
    } else {
      // No store data yet — still try GPS
      await _centerOnGps();
    }
  }

  // ── Map helpers ────────────────────────────────────────────────────────────

  void _initMapAt(LatLng point) {
    setState(() {
      _mapCenter = point;
      _mapReady  = true;
      _placeMarker(point);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mapController.move(point, 15.0);
    });
  }

  Future<void> _centerOnGps() async {
    final pos = await _locationService.getCurrentLocation();
    if (!mounted) return;
    final point = pos != null
        ? LatLng(pos.latitude, pos.longitude)
        : _mapCenter; // keep Tunis default if GPS unavailable
    _initMapAt(point);
  }

  void _placeMarker(LatLng point) {
    _markers
      ..clear()
      ..add(Marker(
        point: point,
        width: 40,
        height: 40,
        child: const Icon(Icons.location_on, color: AppColors.error, size: 36),
      ));
  }

  Future<void> _onMapTap(LatLng point) async {
    setState(() => _placeMarker(point));
    _mapController.move(point, 15.0);

    final address = await _locationService.getAddressFromLatLng(
      point.latitude,
      point.longitude,
    );
    if (address != null && mounted) {
      setState(() {
        _street1Controller.text = address['street'] ?? _street1Controller.text;
        _cityController.text    = address['city']   ?? _cityController.text;
        if (address['state']   != null) _stateController.text   = address['state']!;
        if (address['country'] != null) _countryController.text = address['country']!;
      });
    }
  }

  // ── Image upload ───────────────────────────────────────────────────────────

  Future<void> _updateImage(bool isLogo) async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final authResponse = ref.read(signInControllerProvider).authResponse;
    if (authResponse == null) return;

    await ref
        .read(storeProfileControllerProvider.notifier)
        .uploadAndUpdateStoreImage(
          token:     authResponse.token,
          storeId:   authResponse.userId,
          imageFile: File(image.path),
          isLogo:    isLogo,
        );

    if (mounted) _loadData();
  }

  // ── Save ───────────────────────────────────────────────────────────────────

  void _onSavePressed() {
    if (!_formKey.currentState!.validate()) return;
    _saveProfile();
  }

  Future<void> _saveProfile() async {
    final authResponse = ref.read(signInControllerProvider).authResponse;
    if (authResponse == null) return;

    // If there's a marker on the map, carry its coordinates into the address
    final markerPoint = _markers.isNotEmpty ? _markers.first.point : null;

    final address = StoreAddress(
      street1:   _street1Controller.text.trim(),
      street2:   _street2Controller.text.trim(),
      city:      _cityController.text.trim(),
      zip:       _zipController.text.trim(),
      country:   _countryController.text.trim(),
      state:     _stateController.text.trim(),
      latitude:  markerPoint?.latitude,
      longitude: markerPoint?.longitude,
    );

    await ref
        .read(storeProfileControllerProvider.notifier)
        .updateStoreInfo(
          token:   authResponse.token,
          storeId: authResponse.userId,
          name:    _nameController.text.trim(),
          phone:   _phoneController.text.trim(),
          address: address,
        );

    if (mounted) {
      final state = ref.read(storeProfileControllerProvider);
      if (state.error != null) {
        SnackbarService.showError(context, state.error!);
      } else {
        SnackbarService.showSuccess(context, AppStrings.storeProfileUpdated);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const TabNavigatorStore()),
        );
      }
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final storeState = ref.watch(storeProfileControllerProvider);
    final store      = storeState.store;
    final isLoading  = storeState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.editStoreProfile, style: AppTextStyles.headline5),
        centerTitle: true,
        actions: [
          if (isLoading)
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
            )
          else
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _onSavePressed,
            ),
        ],
      ),
      body: isLoading && store == null
          ? const LoadingWidget(message: AppStrings.loadingStoreProfile)
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.paddingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ── Banner & Logo ──────────────────────────────────────
                    SizedBox(
                      height: 200,
                      child: Stack(
                        children: [
                          // Banner
                          GestureDetector(
                            onTap: () => _updateImage(false),
                            child: Container(
                              width: double.infinity,
                              height: 150,
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(AppDimensions.radiusL),
                                image: store?.banner != null && store!.banner.isNotEmpty
                                    ? DecorationImage(
                                        image: NetworkImage(store.banner),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: store?.banner == null || store!.banner.isEmpty
                                  ? Center(
                                      child: Icon(
                                        Icons.add_a_photo,
                                        color: AppColors.textHint,
                                        size: AppDimensions.iconXL,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          Positioned(
                            right: 8, top: 8,
                            child: CircleAvatar(
                              backgroundColor: AppColors.surface,
                              radius: 16,
                              child: IconButton(
                                icon: Icon(Icons.edit,
                                    size: AppDimensions.iconS,
                                    color: AppColors.textPrimary),
                                onPressed: () => _updateImage(false),
                                padding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          // Logo
                          Positioned(
                            left: 20, bottom: 0,
                            child: GestureDetector(
                              onTap: () => _updateImage(true),
                              child: Container(
                                width: 80, height: 80,
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.surface, width: 2),
                                  image: store?.gravatar != null && store!.gravatar.isNotEmpty
                                      ? DecorationImage(
                                          image: NetworkImage(store.gravatar),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: store?.gravatar == null || store!.gravatar.isEmpty
                                    ? Center(
                                        child: Icon(Icons.person,
                                            color: AppColors.textHint,
                                            size: AppDimensions.iconXL),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                          Positioned(
                            left: 70, bottom: 0,
                            child: CircleAvatar(
                              backgroundColor: AppColors.primary,
                              radius: 12,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.edit, size: 14, color: Colors.white),
                                onPressed: () => _updateImage(true),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimensions.paddingXL),

                    // ── General info ───────────────────────────────────────
                    Text(AppStrings.generalInfo, style: AppTextStyles.headline6),
                    const SizedBox(height: AppDimensions.paddingL),

                    CustomTextField(
                      controller: _nameController,
                      label: AppStrings.storeNameLabel,
                      hint: AppStrings.storeNameHint,
                      validator: (v) =>
                          v == null || v.isEmpty ? AppStrings.fieldRequired : null,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    CustomTextField(
                      controller: _phoneController,
                      label: AppStrings.storePhoneLabel,
                      hint: AppStrings.storePhoneHint,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: AppDimensions.paddingXL),

                    // ── Address ────────────────────────────────────────────
                    Text(AppStrings.address, style: AppTextStyles.headline6),
                    const SizedBox(height: AppDimensions.paddingS),

                    Text(
                      AppStrings.selectPositionOnMap,
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    // Map
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: SizedBox(
                        height: 220,
                        child: !_mapReady
                            ? const Center(child: CircularProgressIndicator())
                            : Stack(
                                children: [
                                  FlutterMap(
                                    mapController: _mapController,
                                    options: MapOptions(
                                      initialCenter: _mapCenter,
                                      initialZoom: 15.0,
                                      onTap: (_, latLng) => _onMapTap(latLng),
                                    ),
                                    children: [
                                      TileLayer(
                                        urlTemplate:
                                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                        userAgentPackageName: 'com.ecoplat.app',
                                      ),
                                      MarkerLayer(markers: _markers),
                                    ],
                                  ),

                                  // Hint label
                                  Positioned(
                                    top: 10, left: 0, right: 0,
                                    child: Center(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(20),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.1),
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.touch_app,
                                                size: 14,
                                                color: AppColors.primary),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Appuyez pour ajuster la position',
                                              style: AppTextStyles.bodySmall
                                                  .copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Re-center button
                                  Positioned(
                                    bottom: 10, right: 10,
                                    child: FloatingActionButton.small(
                                      heroTag: 'edit_recenter',
                                      backgroundColor: Colors.white,
                                      onPressed: _centerOnGps,
                                      child: Icon(Icons.my_location,
                                          color: AppColors.primary),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.paddingL),

                    // Address text fields
                    CustomTextField(
                      controller: _street1Controller,
                      label: AppStrings.addressLine1,
                      hint: AppStrings.addressLine1Hint,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    CustomTextField(
                      controller: _street2Controller,
                      label: AppStrings.addressLine2,
                      hint: AppStrings.addressLine2Hint,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _cityController,
                            label: AppStrings.city,
                            hint: AppStrings.cityHint,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.paddingL),
                        Expanded(
                          child: CustomTextField(
                            controller: _zipController,
                            label: AppStrings.postalCode,
                            hint: AppStrings.postalCodeHint,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    CustomTextField(
                      controller: _stateController,
                      label: AppStrings.stateRegion,
                      hint: AppStrings.stateRegionHint,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    CustomTextField(
                      controller: _countryController,
                      label: AppStrings.country,
                      hint: AppStrings.countryHint,
                      enabled: false,
                    ),
                    const SizedBox(height: AppDimensions.paddingXL),

                    CustomButton(
                      text: AppStrings.saveChanges,
                      onPressed: _onSavePressed,
                      isLoading: isLoading,
                      icon: Icons.save,
                    ),
                    const SizedBox(height: AppDimensions.paddingL),
                  ],
                ),
              ),
            ),
    );
  }
}