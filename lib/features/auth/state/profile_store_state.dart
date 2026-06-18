


import '../../customer_features/stores/models/store.dart';

class StoreProfileState {
  final bool isLoading;
  final Store? store;
  final String? error;
  final String? successMessage;

  const StoreProfileState({
    this.isLoading = false,
    this.store,
    this.error,
    this.successMessage,
  });

  StoreProfileState copyWith({
    bool? isLoading,
    Store? store,
    String? error,
    String? successMessage,
  }) {
    return StoreProfileState(
      isLoading: isLoading ?? this.isLoading,
      store: store ?? this.store,
      error: error ?? this.error,
      successMessage: successMessage ?? this.successMessage,
    );
  }


  @override
  String toString() {
    return 'StoreProfileState(isLoading: $isLoading, store: $store, error: $error, successMessage: $successMessage)';
  }
}