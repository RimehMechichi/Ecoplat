import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';
import '../../../store_features/products/models/product.dart';
import '../../addToOrder/views/add_to_order_screen.dart';
import '../../storedetails/views/details_screen.dart';

class ProductCard extends ConsumerWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const double borderRadius = 12.0;
    final storeController = ref.watch(storeControllerProvider.notifier);

    final logoUrl = storeController.getLogoByStoreId(product.store.id);
    final storeName = storeController.getStoreNameById(product.store.id);

    // ✅ Safe image URL
    final imageUrl = product.images.isNotEmpty 
        ? product.images.first.src 
        : '';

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
        elevation: 1.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  // ✅ Safe — لا يكرش إذا images فارغة
                  AppCachedImage(
                    imageUrl: imageUrl,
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
                                builder: (context) =>
                                    DetailsScreen(storeId: product.store.id),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(AppDimensions.paddingS),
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
              // Details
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
                        Row(
                          children: [
                            // ✅ إذا regularPrice فارغة لا تعرضها
                            if ((product.regularPrice ?? '').isNotEmpty)
                              Text(
                                '${product.regularPrice} DT',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.error,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            const SizedBox(width: AppDimensions.paddingS),
                            Text(
                              '${product.salePrice ?? product.regularPrice ?? ''} DT',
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
                    // ✅ عرض العنوان فقط إذا موجود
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
                            const SizedBox(width: AppDimensions.paddingXS),
                            // ✅ safe check
                            if (product.categories.isNotEmpty)
                              CategoryTag(
                                name: product.categories.first.name,
                              ),
                          ],
                        ),
                        Text(
                          AppStrings.open,
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.textPrimary.withValues(alpha: 0.74),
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
      ),
    );
  }
}