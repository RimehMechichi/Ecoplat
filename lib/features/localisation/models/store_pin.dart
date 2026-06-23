import '../../customer_features/stores/models/store.dart';
import 'package:latlong2/latlong.dart';
import './travel_info.dart';

class StorePin {
  final Store store;
  final LatLng point;
  TravelInfo? travelInfo;

  StorePin(this.store, this.point);
}