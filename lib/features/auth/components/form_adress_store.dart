import 'package:ecoplat/features/customer_features/stores/models/store.dart';
import 'package:ecoplat/core/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../components/search_textfield.dart';
import '../../../services/location_service.dart';

class FormAdressStore extends StatefulWidget {
  final ValueChanged<StoreAddress> onChanged;

  const FormAdressStore({super.key, required this.onChanged});

  @override
  State<FormAdressStore> createState() => _FormAdressStoreState();
}

class _FormAdressStoreState extends State<FormAdressStore> {
  late TextEditingController rueController;
  late TextEditingController villeController;
  late TextEditingController stateController;
  late TextEditingController searchController;

  final MapController mapController = MapController();
  final List<Marker> markers = [];

  String? _zip;
  String? _country;

  @override
  void initState() {
    super.initState();
    rueController = TextEditingController();
    villeController = TextEditingController();
    stateController = TextEditingController();
    searchController = TextEditingController();
  }

  /// Build a StoreAddress from current field values and notify parent
  void _updateVendorForm() {
    final address = StoreAddress(
      street1: rueController.text,
      street2: "", // add another field if needed
      city: villeController.text,
      zip: _zip ?? "",
      country: _country ?? "",
      state: stateController.text,
    );

    widget.onChanged(address);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Choisissez votre position sur la carte ou saisissez une adresse.",
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 16),

          /// Search field
          SearchTextField(
            controller: searchController,
            hintText: "Rechercher une adresse",
            onChanged: (value) async {
              final query = searchController.text;
              if (query.isNotEmpty) {
                final latLng = await LocationService().getLatLngFromAddress(
                  query,
                );
                if (latLng != null) {
                  setState(() {
                    markers.clear();
                    markers.add(
                      Marker(
                        point: latLng,
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.location_on, color: Colors.red),
                      ),
                    );
                  });

                  mapController.move(latLng, 15.0);

                  final address = await LocationService().getAddressFromLatLng(
                    latLng.latitude,
                    latLng.longitude,
                  );
                  if (address != null) {
                    rueController.text = address['street'] ?? "";
                    villeController.text = address['city'] ?? "";
                    stateController.text = address['state'] ?? "";
                    _zip = address['zip'];
                    _country = address['country'];
                    _updateVendorForm();
                  }
                }
              }
            },
            onSubmitted: () {},
          ),
          const SizedBox(height: 16),

          /// Map
          Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              height: 200,
              child: FlutterMap(
                mapController: mapController,
                options: MapOptions(
                  initialCenter: LatLng(36.7940, 10.1772),
                  initialZoom: 13.0,
                  onTap: (_, latLng) async {
                    setState(() {
                      markers.clear();
                      markers.add(
                        Marker(
                          point: latLng,
                          width: 40,
                          height: 40,
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.red,
                          ),
                        ),
                      );
                    });

                    final address = await LocationService()
                        .getAddressFromLatLng(
                          latLng.latitude,
                          latLng.longitude,
                        );
                    if (address != null) {
                      rueController.text = address['street'] ?? "";
                      villeController.text = address['city'] ?? "";
                      stateController.text = address['state'] ?? "";
                      _zip = address['zip'];
                      _country = address['country'];
                      _updateVendorForm();
                    }
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        "https://api.tomtom.com/map/1/tile/basic/main/{z}/{x}/{y}.png?key=NSy70QKjR3Ze4pdPYPQc2GCvLYJ8M7TR",
                    userAgentPackageName: 'com.votre.app',
                  ),
                  MarkerLayer(markers: markers),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          /// Rue
          TextFormField(
            controller: rueController,
            validator: requiredValidator.call,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.text,
            decoration: const InputDecoration(hintText: "Rue"),
            onChanged: (_) => _updateVendorForm(),
          ),
          const SizedBox(height: 16),

          /// Ville
          TextFormField(
            controller: villeController,
            validator: requiredValidator.call,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.text,
            decoration: const InputDecoration(hintText: "Ville"),
            onChanged: (_) => _updateVendorForm(),
          ),
          const SizedBox(height: 16),

          /// State
          TextFormField(
            controller: stateController,
            validator: requiredValidator.call,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.text,
            decoration: const InputDecoration(hintText: "État / Région"),
            onChanged: (_) => _updateVendorForm(),
          ),
        ],
      ),
    );
  }
}
