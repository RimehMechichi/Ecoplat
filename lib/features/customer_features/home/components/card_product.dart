import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';

import '../../../store_features/products/models/product.dart';
import '../../addToOrder/views/add_to_order_screen.dart';
import '../../products/views/details_screen.dart';

class ProductCard extends ConsumerWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const borderRadius = 12.0;
    final storeController = ref.watch(storeControllerProvider.notifier);
    final logoUrl = storeController.getLogoByStoreId(product.store.id);
    final storeName = storeController.getStoreNameById(product.store.id);
    final isOutOfStock = product.isOutOfStock;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddToOrderScreen(product: product),
          ),
        );
      },
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Stack(
            children: [
              Opacity(
                opacity: isOutOfStock ? 0.48 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        AppCachedImage(
                          imageUrl: product.firstImageUrl,
                          fit: BoxFit.cover,
                          height: 140,
                          width: double.infinity,
                        ),
                        Positioned(
                          bottom: 5,
                          left: 10,
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => DetailsScreen(
                                        storeId: product.store.id,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(
                                    AppDimensions.paddingS,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.shadow,
                                        spreadRadius: 1,
                                        blurRadius: 3,
                                      ),
                                    ],
                                  ),
                                  child: logoUrl != null
                                      ? ClipOval(
                                          child: AppCachedImage(
                                            imageUrl: logoUrl,
                                            width: 50,
                                            height: 50,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      : CircleAvatar(
                                          radius: 25,
                                          backgroundColor: AppColors.primary,
                                          child: Icon(
                                            Icons.store,
                                            size: AppDimensions.iconL,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                storeName ?? '',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppDimensions.paddingM),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  product.name,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: AppDimensions.paddingS),
                              Row(
                                children: [
                                  if (product.onSale &&
                                      product.regularPrice.isNotEmpty) ...[
                                    Text(
                                      '${product.regularPrice} DT',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.error,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: AppDimensions.paddingS,
                                    ),
                                  ],
                                  Text(
                                    '${product.displayPrice} DT',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.success,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: AppDimensions.paddingXS),
                          if (product.store.address.city.isNotEmpty)
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: AppDimensions.iconS,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: AppDimensions.paddingXS),
                                Expanded(
                                  child: Text(
                                    [
                                      product.store.address.street1,
                                      product.store.address.city,
                                    ].where((s) => s.isNotEmpty).join(', '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: AppDimensions.paddingS),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Rating(rating: 2.5),
                                  const SizedBox(
                                    width: AppDimensions.paddingXS,
                                  ),
                                  if (product.categories.isNotEmpty)
                                    CategoryTag(
                                      name: product.categories.first.name,
                                    ),
                                ],
                              ),
                              Text(
                                product.stockLabel,
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: isOutOfStock
                                      ? AppColors.error
                                      : AppColors.textPrimary.withValues(
                                          alpha: 0.74,
                                        ),
                                  fontWeight: isOutOfStock
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (isOutOfStock)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      color: Colors.white.withValues(alpha: 0.30),
                    ),
                  ),
                ),
              if (isOutOfStock)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Rupture de stock',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
