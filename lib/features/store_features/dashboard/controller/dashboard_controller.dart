import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../model/store_stats.dart';
import '../repository/dashboard_repository.dart';

final dashboardControllerProvider =
    StateNotifierProvider.autoDispose<DashboardController, AsyncValue<StoreStats>>((ref) {
      return DashboardController(ref.watch(dashboardRepositoryProvider));
    });

class DashboardController extends StateNotifier<AsyncValue<StoreStats>> {
  final DashboardRepository _repository;

  DashboardController(this._repository) : super(const AsyncValue.loading()) {
    loadStats();
  }

  Future<void> loadStats() async {
    try {
      state = const AsyncValue.loading();
      final stats = await _repository.fetchStoreStats();
      state = AsyncValue.data(stats);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}