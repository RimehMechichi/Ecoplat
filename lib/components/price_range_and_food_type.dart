import 'package:flutter/material.dart';
import 'package:ecoplat/core/core.dart';
import '../features/customer_features/addToOrder/models/enum/food_type.dart';
import '../components/small_dot.dart';

class PriceRangeAndFoodtype extends StatelessWidget {
  final String priceRange;
  final List<String> foodType;
  final List<FoodType> foodTypes;

  // Constructor with List<String> (for backward compatibility)
  const PriceRangeAndFoodtype({
    super.key,
    this.priceRange = "\$\$",
    required this.foodType,
  }) : foodTypes = const [];

  // Named constructor for enum support
  const PriceRangeAndFoodtype.fromEnum({
    super.key,
    this.priceRange = "\$\$",
    required this.foodTypes,
  }) : foodType = const [];

  // Named constructor for string list support
  const PriceRangeAndFoodtype.fromStringList({
    super.key,
    this.priceRange = "\$\$",
    required this.foodType,
  }) : foodTypes = const [];

  @override
  Widget build(BuildContext context) {
    // Use enum version if available
    if (foodTypes.isNotEmpty) {
      return Row(
        children: [
          Text(
            priceRange,
            style: AppTextStyles.bodyMedium,
          ),
          ...List.generate(
            foodTypes.length,
            (index) => Row(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingS,
                  ),
                  child: SmallDot(),
                ),
                Text(
                  foodTypes[index].localizedName,
                  style: AppTextStyles.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      );
    }

    // Use string version as fallback
    return Row(
      children: [
        Text(
          priceRange,
          style: AppTextStyles.bodyMedium,
        ),
        ...List.generate(
          foodType.length,
          (index) => Row(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingS,
                ),
                child: SmallDot(),
              ),
              Text(
                foodType[index],
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}