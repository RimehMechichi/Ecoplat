import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/core.dart';
import '../../../services/location_service.dart';
import '../../customer_features/stores/models/store_address.dart';

class FormAddressStore extends StatefulWidget {
  final ValueChanged<StoreAddress> onChanged;

  const FormAddressStore({super.key, required this.onChanged});

  @override
  State<FormAddressStore> createState() => _FormAddressStoreState();
}

class _FormAddressStoreState extends State<FormAddressStore> {
  late TextEditingController streetController;
  late TextEditingController cityController;
  late TextEditingController stateController;
  late TextEditingController searchController;

  final MapController _mapController = MapController();
  final List<Marker> _markers = [];
  final LocationService _locationService = LocationService();

  // Default: Tunis center — overridden by GPS on init
  LatLng _mapCenter = const LatLng(36.7940, 10.1772);
  bool _locating = true; // shows a loader until GPS resolves

  String? _zip;
  String? _country;

  @override
  void initState() {
    super.initState();
    streetController = TextEditingController();
    cityController   = TextEditingController();
    stateController  = TextEditingController();
    searchController = TextEditingController();

    // Try to center map on vendor's current position right away
    _centerOnCurrentLocation();
  }

  @override
  void dispose() {
    streetController.dispose();
    cityController.dispose();
    stateController.dispose();
    searchController.dispose();
    super.dispose();
  }

  // ── GPS auto-center ────────────────────────────────────────────────────────

  Future<void> _centerOnCurrentLocation() async {
    final position = await _locationService.getCurrentLocation();
    if (!mounted) return;

    if (position != null) {
      final latLng = LatLng(position.latitude, position.longitude);
      setState(() {
        _mapCenter = latLng;
        _locating = false;
      });
      // Small delay so the map widget is laid out before we call move()
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _mapController.move(latLng, 15.0);
      });
      // Reverse-geocode to pre-fill the address fields
      await _applyLatLng(latLng);
    } else {
      setState(() => _locating = false);
    }
  }

  // ── Shared helpers ─────────────────────────────────────────────────────────

  void _placeMarker(LatLng latLng) {
    setState(() {
      _markers
        ..clear()
        ..add(
          Marker(
            point: latLng,
            width: 40,
            height: 40,
            child: const Icon(Icons.location_on, color: AppColors.error),
          ),
        );
    });
  }

  Future<void> _applyLatLng(LatLng latLng) async {
    _placeMarker(latLng);
    final address = await _locationService.getAddressFromLatLng(
      latLng.latitude,
      latLng.longitude,
    );
    if (address != null) _applyAddress(address);
  }

  void _applyAddress(Map<String, String> address) {
    streetController.text = address['street'] ?? '';
    cityController.text   = address['city']   ?? '';
    if (address['state'] != null) stateController.text = address['state']!;
    _zip     = address['zip']     ?? _zip;
    _country = address['country'] ?? _country;
    _updateVendorForm();
  }

  void _updateVendorForm() {
    widget.onChanged(
      StoreAddress(
        street1: streetController.text,
        street2: '',
        city:    cityController.text,
        zip:     _zip     ?? '',
        country: _country ?? '',
        state:   stateController.text,
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.selectPositionOnMap, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppDimensions.paddingM),

          // Search bar
          SearchTextField(
            controller: searchController,
            hintText: AppStrings.searchAddress,
            onChanged: (value) async {
              final query = searchController.text;
              if (query.isEmpty) return;

              final latLng =
                  await _locationService.getLatLngFromAddress(query);
              if (latLng == null) return;

              _mapController.move(latLng, 15.0);
              await _applyLatLng(latLng);
            },
            onSubmitted: () {},
          ),
          const SizedBox(height: AppDimensions.paddingM),

          // Map
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            ),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              height: 200,
              child: _locating
                  // Show a spinner while we wait for GPS
                  ? const Center(child: CircularProgressIndicator())
                  : Stack(
                      children: [
                        FlutterMap(
                          mapController: _mapController,
                          options: MapOptions(
                            initialCenter: _mapCenter,
                            initialZoom: 15.0,
                            onTap: (_, latLng) async {
                              _mapController.move(latLng, 15.0);
                              await _applyLatLng(latLng);
                            },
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

                        // Re-center button
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: FloatingActionButton.small(
                            heroTag: 'vendeur_recenter',
                            backgroundColor: Colors.white,
                            onPressed: () async {
                              final pos =
                                  await _locationService.getCurrentLocation();
                              if (pos == null || !mounted) return;
                              final latLng =
                                  LatLng(pos.latitude, pos.longitude);
                              _mapController.move(latLng, 15.0);
                              await _applyLatLng(latLng);
                            },
                            child: Icon(
                              Icons.my_location,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingM),

          // Address fields
          TextFormField(
            controller: streetController,
            validator: requiredValidator.call,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(hintText: AppStrings.street),
            onChanged: (_) => _updateVendorForm(),
          ),
          const SizedBox(height: AppDimensions.paddingM),

          TextFormField(
            controller: cityController,
            validator: requiredValidator.call,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(hintText: AppStrings.city),
            onChanged: (_) => _updateVendorForm(),
          ),
          const SizedBox(height: AppDimensions.paddingM),

          TextFormField(
            controller: stateController,
            validator: requiredValidator.call,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(hintText: AppStrings.stateRegion),
            onChanged: (_) => _updateVendorForm(),
          ),
        ],
      ),
    );
  }
}