import 'package:flutter/material.dart';
import 'package:ecoplat/core/core.dart';
//import '../../../../components/scalton/section_title.dart';

class PriceRange extends StatelessWidget {
  const PriceRange({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: AppStrings.priceRange,
          press: () {},
          isMainSection: false,
        ),
        const SizedBox(height: AppDimensions.paddingL),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const SizedBox(width: AppDimensions.paddingL),
              ...List.generate(
                5,
                (index) => Padding(
                  padding: const EdgeInsets.only(right: AppDimensions.paddingL),
                  child: RoundedButton(
                    index: index,
                    isActive: index == 2,
                    press: () {},
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class RoundedButton extends StatelessWidget {
  const RoundedButton({
    super.key,
    this.isActive = false,
    required this.index,
    required this.press,
  });

  final bool isActive;
  final int index;
  final VoidCallback press;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: isActive ? AppColors.primary : AppColors.input,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(100),
            side: BorderSide(
              color: isActive
                  ? AppColors.primary
                  : AppColors.textSecondary.withValues(alpha: 0.1),
            ),
          ),
        ),
        onPressed: press,
        child: Text(
          "\$" * (index + 1),
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.normal,
            color: isActive ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}