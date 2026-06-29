import 'package:flutter_riverpod/legacy.dart';
import '../../stores/models/store.dart';
import '../../../../services/stores_service.dart';
import '../../../../core/constants/auth_local_storage.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/distance.dart';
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
      final stores = await _storeService.getStores(page: nextPage);

      // ✅ فلترة بالمسافة
      final filteredStores = await _filterNearbyStores(stores);

      state = state.copyWith(
        stores: loadMore ? [...state.stores, ...filteredStores] : filteredStores,
        isLoading: false,
        hasMore: stores.isNotEmpty,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // ✅ فلتر المحلات القريبة
  Future<List<Store>> _filterNearbyStores(List<Store> stores) async {
    final location = await AuthLocalStorage.getLocationUser();

    // ما عندهاش location — اعرض الكل
    if (location == null) {
      logger.d("No user location — showing all stores");
      return stores;
    }

    final userLat = location['latitude']!;
    final userLon = location['longitude']!;
    const maxDistanceKm = 20.0;

    logger.d("User location: $userLat, $userLon — filtering stores within ${maxDistanceKm}km");

    final nearby = stores.where((store) {
      // Store ما عندهاش coordinates — اعرضه برك
      if (!store.hasLocation) return true;

      final dist = DistanceUtils.calculateDistance(
        userLat, userLon,
        store.latitude!, store.longitude!,
      );

      logger.d("Store ${store.storeName} — distance: ${dist.toStringAsFixed(1)}km");
      return dist <= maxDistanceKm;
    }).toList();

    nearby.sort((a, b) {
      final dA = a.hasLocation
          ? DistanceUtils.calculateDistance(userLat, userLon, a.latitude!, a.longitude!)
          : 999.0;
      final dB = b.hasLocation
          ? DistanceUtils.calculateDistance(userLat, userLon, b.latitude!, b.longitude!)
          : 999.0;
      return dA.compareTo(dB);
    });

    logger.d("Nearby stores: ${nearby.length}/${stores.length}");
    return nearby;
  }

  // ✅ Helper — get distance for a store
  Future<double?> getStoreDistance(Store store) async {
    if (!store.hasLocation) return null;
    final location = await AuthLocalStorage.getLocationUser();
    if (location == null) return null;
    return DistanceUtils.calculateDistance(
      location['latitude']!,
      location['longitude']!,
      store.latitude!,
      store.longitude!,
    );
  }

  String? getLogoByStoreId(int storeId) {
    try {
      return state.stores.firstWhere((s) => s.id == storeId).gravatar;
    } catch (e) {
      return null;
    }
  }

  String? getStoreNameById(int storeId) {
    try {
      return state.stores.firstWhere((s) => s.id == storeId).storeName;
    } catch (e) {
      return null;
    }
  }

  Store? findStoreById(int storeId) {
    try {
      return state.stores.firstWhere((s) => s.id == storeId);
    } catch (e) {
      logger.e("Store not found: $storeId");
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

  Future<void> getStoresByCategory(int categoryId) async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, error: '');
    try {
      final stores = await _storeService.getStoresByCategory(categoryId);
      final filtered = await _filterNearbyStores(stores);
      state = state.copyWith(stores: filtered, isLoading: false, currentPage: 1);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clearError() => state = state.copyWith(error: '');
  Future<void> refreshStores() async => getStores(loadMore: false);
  Future<void> loadMoreStores() async {
    if (state.isLoading || !state.hasMore) return;
    await getStores(loadMore: true);
  }
  void clearStores() => state = state.copyWith(stores: []);
}