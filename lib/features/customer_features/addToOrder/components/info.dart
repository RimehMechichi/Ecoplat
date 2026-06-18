// lib/features/customer_features/addToOrder/components/info.dart
import 'package:flutter/material.dart';
import 'package:ecoplat/core/core.dart';
import '../models/enum/food_type.dart';
import '../../../../components/price_range_and_food_type.dart';

class Info extends StatelessWidget {
  const Info({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1.33,
          child: Image.asset(
            "assets/images/Header-image.png",
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: AppDimensions.paddingL),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.cookieSandwich,
                style: AppTextStyles.titleLarge,
              ),
              const SizedBox(height: AppDimensions.paddingS),
              Text(
                AppStrings.cookieSandwichDescription,
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: AppDimensions.paddingL),
              // Use fromStringList constructor to pass strings
              PriceRangeAndFoodtype.fromStringList(
                foodType: [
                  'Chinese',
                  'American',
                  'Deshi food',
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}