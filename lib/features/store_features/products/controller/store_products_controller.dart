import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/product.dart';
import 'dart:io';
import '../../../../core/core.dart';
import 'package:ecoplat/services/products_service.dart';

final storeProductsControllerProvider =
    StateNotifierProvider<StoreProductsController, AsyncValue<List<Product>>>((
      ref,
    ) {
      final productService = ref.read(productServiceProvider);
      final authState = ref.read(signInControllerProvider);
      return StoreProductsController(
        productService,
        authState.authResponse?.token,
        ref,
      );
    });

class StoreProductsController extends StateNotifier<AsyncValue<List<Product>>> {
  final ProductService productService;
  final String? token;
  final Ref _ref;
  String currentStatus = 'all';

  StoreProductsController(this.productService, this.token, this._ref)
    : super(const AsyncValue.loading()) {
    loadProducts();
  }

  Future<void> loadProducts({String status = 'all'}) async {
    if (token == null) {
      state = const AsyncValue.error(
        "User not authenticated",
        StackTrace.empty,
      );
      return;
    }

    currentStatus = status;
    state = const AsyncValue.loading();

    try {
      final products = await productService.getMyProducts(
        token: token!,
        status: status,
      );
      state = AsyncValue.data(products);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  void filterProducts(String status) {
    loadProducts(status: status);
  }

  Future<void> deleteProduct(int productId) async {
    if (token == null || token!.isEmpty) {
      throw Exception(AppStrings.userNotLoggedIn);
    }

    final previousProducts = state.value ?? const <Product>[];
    state = AsyncValue.data(
      previousProducts.where((product) => product.id != productId).toList(),
    );

    try {
      await productService.deleteProduct(productId, token!);
      await loadProducts(status: currentStatus);
    } catch (_) {
      state = AsyncValue.data(previousProducts);
      rethrow;
    }
  }

  Future<void> updateProductWithImages({
    required int productId,
    required Map<String, dynamic> updateData,
    List<File> newImages = const [],
    List<int> existingImageIds = const [],
  }) async {
    if (token == null) return;

    try {
      List<int> newImageIds = [];
      for (var imageFile in newImages) {
        final id = await productService.uploadImage(imageFile, token!);
        newImageIds.add(id);
      }

      final allImageIds = [...existingImageIds, ...newImageIds];

      final Map<String, dynamic> finalData = Map.from(updateData);
      if (allImageIds.isNotEmpty) {
        finalData['images'] = allImageIds.map((id) => {'id': id}).toList();
      } else {
        finalData['images'] = allImageIds.map((id) => {'id': id}).toList();
      }

      await productService.updateProduct(productId, finalData, token!);

      // ✅ Check if product status changed and notify vendor
      final currentProducts = state.value ?? [];
      final product = currentProducts.firstWhere(
        (p) => p.id == productId,
        orElse: () => throw Exception('Product not found'),
      );

      // If product is being approved (status changes to publish)
      if (updateData.containsKey('status')) {
        final newStatus = updateData['status'];
        final oldStatus = product.status;

        if (newStatus == 'publish' && oldStatus != 'publish') {
          // Product approved
          try {
            final notificationService = _ref.read(notificationServiceProvider);
            await notificationService.notifyVendorProductApproved(
              productName: product.name,
              productId: productId.toString(),
              vendorId: product.store.id.toString(), // ✅ FIXED
            );
          } catch (e) {
            debugPrint('Notification error: $e');
          }
        } else if (newStatus == 'draft' && oldStatus == 'publish') {
          // Product rejected/unpublished
          try {
            final notificationService = _ref.read(notificationServiceProvider);
            await notificationService.notifyVendorProductRejected(
              productName: product.name,
              productId: productId.toString(),
              vendorId: product.store.id.toString(), // ✅ FIXED
              reason: updateData['reject_reason'] as String?,
            );
          } catch (e) {
            debugPrint('Notification error: $e');
          }
        }
      }

      loadProducts(status: currentStatus);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
}
