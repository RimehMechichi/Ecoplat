import 'package:flutter_riverpod/legacy.dart';

import '../../stores/models/store.dart';

import '../../../../services/stores_service.dart';
import '../../../../core/utils/logger.dart';
import '../state/store_state.dart';

class StoreController extends StateNotifier<StoreState> {
  final StoreService _storeService;
  StoreController(this._storeService) : super(StoreState()) {
    _initialize();
  }
  void _initialize() async {
    await getStores();
  }

  Future<void> getStores({bool loadMore = false}) async {
    if (state.isLoading) return;

    final nextPage = loadMore ? state.currentPage + 1 : 1;

    state = state.copyWith(isLoading: true, error: '', currentPage: nextPage);

    try {
      // Fetch stores from API
      final stores = await _storeService.getStores(page: nextPage);

      /*
      List<Store> nearbyStores = [];
      for (final store in stores) {
        try {

          final fullAddress =
              "${store.address.fullAddress}";

          logger.d("Full adress ${fullAddress}");
          // Get coordinates from Maps.co
          final geo = await _storeService.getCoordinates(state: store.address.state,
            street1: store.address.street1,
            city: store.address.city,
            country: store.address.country,
            zip: store.address.zip,

          );

        } catch (e) {
          logger.e("Error geocoding store ${store.id}: $e");
        }
      }*/
      /*  if (location != null) {
        final userLat = location['latitude']!;
        final userLon = location['longitude']!;
        const maxDistanceKm = 10; // radius filter

        for (final store in stores) {
          try {

            final fullAddress =
                "${store.address.fullAddress}";

            logger.d("Full adress ${fullAddress}");
            // Get coordinates from Maps.co
            final geo = await _storeService.getCoordinates(fullAddress);

            if (geo != null) {
              final dist = calculateDistance(
                userLat,
                userLon,
                geo.latitude,
                geo.longitude,
              );

              if (dist <= maxDistanceKm) {
                // Attach coordinates to store if needed
              //  store.latitude = geo.latitude;
//                store.longitude = geo.longitude;

                nearbyStores.add(store);
              }
            }
          } catch (e) {
            logger.e("Error geocoding store ${store.id}: $e");
          }
        }
      } else {
        // If no user location, keep all stores
        nearbyStores = stores;
      }*/

      state = state.copyWith(
        stores: loadMore ? [...state.stores, ...stores] : stores,
        isLoading: false,
        hasMore: stores.isNotEmpty,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  String? getLogoByStoreId(int storeId) {
    try {
      final store = state.stores.firstWhere((s) => s.id == storeId);
      return store.gravatar;
    } catch (e) {
      // logger.e("Logo not found for store $storeId: $e");
      return null;
    }
  }

  String? getStoreNameById(int storeId) {
    try {
      final store = state.stores.firstWhere((s) => s.id == storeId);
      return store.storeName;
    } catch (e) {
      //  logger.e("Store name not found for store $storeId: $e");
      return null;
    }
  }

  Store? findStoreById(int storeId) {
    try {
      final store = state.stores.firstWhere((s) => s.id == storeId);
      return store;
    } catch (e) {
      logger.e("Store not found for store $storeId: $e");
      return null;
    }
  }

  Future<Store> getStoreById(int storeId) async {
    try {
      return await _storeService.getStoreById(storeId);
    } catch (e) {
      throw Exception('Failed to load store: $e');
    }
  }

  // Get stores by category
  Future<void> getStoresByCategory(int categoryId) async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: '');

    try {
      final stores = await _storeService.getStoresByCategory(categoryId);
      state = state.copyWith(stores: stores, isLoading: false, currentPage: 1);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // Clear error
  void clearError() {
    state = state.copyWith(error: '');
  }

  // Refresh stores
  Future<void> refreshStores() async {
    await getStores(loadMore: false);
  }

  // Load more stores for pagination
  Future<void> loadMoreStores() async {
    if (state.isLoading || !state.hasMore) return;
    await getStores(loadMore: true);
  }

  // Clear all stores
  void clearStores() {
    state = state.copyWith(stores: []);
  }
}
