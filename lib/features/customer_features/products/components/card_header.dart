import 'package:flutter/material.dart';
import 'package:ecoplat/core/core.dart';
//import '../../../../components/app_cached_image.dart';
//import '../../../../components/rating_with_counter.dart';

class StoreHeaderCard extends StatelessWidget {
  final String storeName;
  final String address;
  final double rating;
  final String phone;
  final String imageUrl;

  const StoreHeaderCard({
    super.key,
    required this.storeName,
    required this.address,
    required this.rating,
    required this.phone,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      child: Center(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipOval(
              child: AppCachedImage(
                imageUrl: imageUrl,
                width: 84,
                height: 84,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: AppDimensions.paddingXL),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    storeName,
                    style: AppTextStyles.headline5.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingXS),
                  Text(
                    address,
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: AppDimensions.paddingS),
                  RatingWithCounter(
                    rating: rating,
                    numOfRating: 4,
                  ),
                  const SizedBox(height: AppDimensions.paddingS),
                  Row(
                    children: [
                      Icon(
                        Icons.phone,
                        color: AppColors.primary,
                        size: AppDimensions.iconM,
                      ),
                      const SizedBox(width: AppDimensions.paddingXS),
                      Text(
                        phone,
                        style: AppTextStyles.bodyMedium,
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