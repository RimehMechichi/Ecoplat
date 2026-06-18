import 'package:flutter/material.dart';
import 'package:ecoplat/core/core.dart';

class RequiredSectionTitle extends StatelessWidget {
  const RequiredSectionTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          maxLines: 1,
          style: AppTextStyles.titleLarge,
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingS,
            vertical: AppDimensions.paddingXS,
          ),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.2),
            borderRadius: const BorderRadius.all(
              Radius.circular(AppDimensions.radiusXS),
            ),
          ),
          child: Text(
            AppStrings.required,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.accent,
            ),
          ),
        ),
      ],
    );
  }
}