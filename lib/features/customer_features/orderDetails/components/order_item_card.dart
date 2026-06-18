import 'package:flutter/material.dart';
import 'package:ecoplat/core/core.dart';
import '../../../../components/app_cached_image.dart';

class OrderedItemCard extends StatelessWidget {
  final int numOfItem;
  final String title;
  final String imageProduct;
  final double price;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onDelete;

  const OrderedItemCard({
    super.key,
    required this.numOfItem,
    required this.title,
    required this.imageProduct,
    required this.price,
    required this.onIncrease,
    required this.onDecrease,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).scaffoldBackgroundColor,
      margin: const EdgeInsets.symmetric(vertical: AppDimensions.paddingS),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingM),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image
            SizedBox(
              height: 80,
              width: 80,
              child: ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppDimensions.radiusS),
                ),
                child: AppCachedImage(
                  imageUrl: imageProduct,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: AppDimensions.paddingM),

            // Text + actions
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppTextStyles.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        "${price.toStringAsFixed(2)} DT",
                        style: AppTextStyles.titleMedium.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      IconButton(
                        onPressed: onDelete,
                        icon: Icon(
                          Icons.delete,
                          color: AppColors.error,
                          size: AppDimensions.iconM,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.paddingS),

                  // Quantity controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: onDecrease,
                            icon: Icon(
                              Icons.remove_circle_outline,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            numOfItem.toString(),
                            style: AppTextStyles.titleMedium,
                          ),
                          IconButton(
                            onPressed: onIncrease,
                            icon: Icon(
                              Icons.add_circle_outline,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NumOfItems extends StatelessWidget {
  const NumOfItems({super.key, required this.numOfItem});

  final int numOfItem;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      width: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(AppDimensions.radiusXS)),
        border: Border.all(
          width: 0.5,
          color: AppColors.textSecondary.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        numOfItem.toString(),
        style: AppTextStyles.labelLarge.copyWith(
          color: AppColors.primary,
        ),
      ),
    );
  }
}