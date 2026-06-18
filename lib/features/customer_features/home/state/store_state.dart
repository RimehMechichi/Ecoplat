// store_state.dart
import '../../stores/models/store.dart';


class StoreState {
  final List<Store> stores;
  final bool isLoading;
  final String error;
  final bool hasMore;
  final int currentPage;

  StoreState({
    this.stores = const [],
    this.isLoading = false,
    this.error = '',
    this.hasMore = true,
    this.currentPage = 1,
  });

  StoreState copyWith({
    List<Store>? stores,
    bool? isLoading,
    String? error,
    bool? hasMore,
    int? currentPage,
  }) {
    return StoreState(
      stores: stores ?? this.stores,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}