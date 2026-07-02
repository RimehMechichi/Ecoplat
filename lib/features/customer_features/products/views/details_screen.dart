// lib/features/customer_features/products/views/details_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';
import '../../../store_features/products/models/product.dart';
import '../../stores/models/store.dart';
import '../../addToOrder/views/add_to_order_screen.dart';
import '../components/card_header.dart';
import '../state/product_state.dart';

class DetailsScreen extends ConsumerWidget {
  final int storeId;
  const DetailsScreen({super.key, required this.storeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productState = ref.watch(productsStoreControllerProvider(storeId));
    final storeController = ref.watch(storeControllerProvider.notifier);
    final Store? store = storeController.findStoreById(storeId);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            StoreHeaderCard(
              storeName: store?.storeName ?? AppStrings.unknownStore,
              address: "${store?.address.street1 ?? ''}, ${store?.address.city ?? ''}, ${store?.address.state ?? ''}",
              rating: store?.rating.numericRating ?? 0.0,
              phone: "+216 ${store?.phone ?? ''}",
              imageUrl: store?.gravatar ?? '',
            ),
            Expanded(
              child: _buildContent(context, productState),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ProductState productState) {
    if (productState.isLoading && productState.products.isEmpty) {
      return const LoadingWidget(message: AppStrings.loadingProducts);
    }

    if (productState.error.isNotEmpty) {
      return ErrorStateWidget(
        message: productState.error,
        onRetry: () {
          // Retry logic - refresh products for this store
        },
        buttonText: AppStrings.retry,
      );
    }

    if (productState.products.isEmpty) {
      return EmptyStateWidget(
        title: AppStrings.noProductsAvailable,
        message: AppStrings.noProductsMessage,
        icon: Icons.inventory_2_outlined,
      );
    }

    final grouped = _groupProductsByCategory(productState.products);
    return ListView(
      padding: const EdgeInsets.only(bottom: AppDimensions.paddingL),
      children: grouped.entries.map((entry) {
        return _buildCategorySection(context, entry.key, entry.value);
      }).toList(),
    );
  }

  Map<String, List<Product>> _groupProductsByCategory(List<Product> products) {
    final Map<String, List<Product>> grouped = {};
    for (final product in products) {
      if (product.categories.isNotEmpty) {
        for (final category in product.categories) {
          grouped.putIfAbsent(category.name, () => []).add(product);
        }
      } else {
        grouped.putIfAbsent(AppStrings.uncategorized, () => []).add(product);
      }
    }
    return grouped;
  }

  Widget _buildCategorySection(
    BuildContext context,
    String categoryName,
    List<Product> products,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingL,
            vertical: AppDimensions.paddingS,
          ),
          child: Text(
            categoryName,
            style: AppTextStyles.headline6,
          ),
        ),
        ...products.map((product) => Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingL,
            vertical: AppDimensions.paddingS,
          ),
          child: ItemCard(
            title: product.name,
            description: product.shortDescription.isNotEmpty
                ? product.cleanShortDescription
                : AppStrings.noDescription,
            image: product.images.isNotEmpty ? product.images[0].src : '',
            foodType: product.categories.isNotEmpty
                ? product.categories.first.name
                : AppStrings.various,
            price: product.salePrice,
            oldPrice: product.regularPrice,
            press: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddToOrderScreen(product: product),
                ),
              );
            },
          ),
        )),
        const SizedBox(height: AppDimensions.paddingM),
      ],
    );
  }
}