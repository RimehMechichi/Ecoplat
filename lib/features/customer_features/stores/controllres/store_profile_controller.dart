import 'dart:io';
import 'package:ecoplat/features/customer_features/stores/models/store.dart';
import 'package:ecoplat/services/stores_service.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../auth/state/profile_store_state.dart';

class StoreProfileController extends StateNotifier<StoreProfileState> {
  final StoreService _storeService;

  StoreProfileController(this._storeService) : super(const StoreProfileState());

  void reset() {
    state = const StoreProfileState();
  }

  Future<void> loadStore(int storeId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final store = await _storeService.getStoreById(storeId);
      state = state.copyWith(isLoading: false, store: store);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load store: $e',
      );
    }
  }

  Future<void> updateStoreInfo({
    required String token,
    required int storeId,
    String? name,
    String? phone,
    StoreAddress? address,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    final Map<String, dynamic> data = {};
    if (name != null) data['store_name'] = name;
    if (phone != null) data['phone'] = phone;
    if (address != null) {
      data['address'] = address.toJson();
    }

    try {
      final updatedStore = await _storeService.updateStore(
        storeId,
        data,
        token,
      );
      state = state.copyWith(
        isLoading: false,
        store: updatedStore,
        successMessage: 'Store profile updated successfully!',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to update profile: $e',
      );
    }
  }

  // Deprecated: wrapper for backward compatibility or direct use
  Future<void> updateStoreAddress(
    String token,
    int storeId,
    StoreAddress storeAddress,
  ) async {
    return updateStoreInfo(
      token: token,
      storeId: storeId,
      address: storeAddress,
    );
  }

  Future<void> uploadAndUpdateStoreImage({
    required String token,
    required int storeId,
    required File imageFile,
    bool isLogo = true,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      // Step 1: Upload file using BaseService.uploadFile
      // The method signature is: uploadFile(endpoint, filePath:, fieldName:, token:)
      final response = await _storeService.uploadFile(
        'https://ecoplat.tn/wp-json/wp/v2/media',
        filePath: imageFile.path,
        fieldName: 'file',
        token: token,
      );

      // Get the media ID from the response
      final mediaId = response.data['id'] as int;

      // Step 2: Update store with media ID
      final updateData = {
        if (isLogo)
          'gravatar_id': mediaId.toString()
        else
          'banner_id': mediaId.toString(),
      };

      final updatedStore = await _storeService.updateStore(
        storeId,
        updateData,
        token,
      );

      state = state.copyWith(
        isLoading: false,
        store: updatedStore,
        successMessage: 'Image uploaded and store updated successfully!',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to upload image: $e',
      );
    }
  }

  void setError(String error) {
    state = state.copyWith(error: error);
  }

  void clearError() {
    if (state.error != null) {
      state = state.copyWith(error: null);
    }
  }

  // Clear success message
  void clearSuccessMessage() {
    if (state.successMessage != null) {
      state = state.copyWith(successMessage: null);
    }
  }
}