import 'package:flutter/material.dart';
import 'package:ecoplat/core/core.dart';
//import '../../../../components/category_box.dart';
import '../../../store_features/products/models/category.dart';

class CategoryCarousel extends StatelessWidget {
  final List<Category> categories;
  final int activeCategoryId;
  final Function(int) onCategoryTap;

  const CategoryCarousel({
    super.key,
    required this.activeCategoryId,
    required this.categories,
    required this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 35,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        itemCount: categories.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            // First item is "All"
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6.0),
              child: GestureDetector(
                onTap: () => onCategoryTap(0),
                child: CategoryBox(
                  name: AppStrings.all,
                  backgroundColor: activeCategoryId == 0 ? AppColors.primary : AppColors.grey,
                  textColor: activeCategoryId == 0 ? Colors.white : AppColors.primary,
                ),
              ),
            );
          }

          final category = categories[index - 1];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0),
            child: GestureDetector(
              onTap: () => onCategoryTap(category.id),
              child: CategoryBox(
                name: category.name,
                backgroundColor: activeCategoryId == category.id ? AppColors.primary : AppColors.grey,
                textColor: activeCategoryId == category.id ? Colors.white : AppColors.primary,
              ),
            ),
          );
        },
      ),
    );
  }
}