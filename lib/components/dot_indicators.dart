import 'package:flutter/material.dart';
import 'package:ecoplat/core/core.dart';

class DotIndicator extends StatelessWidget {
  const DotIndicator({
    super.key,
    this.isActive = false,
    this.activeColor = AppColors.primary,
    this.inActiveColor = AppColors.textHint,
  });

  final bool isActive;
  final Color activeColor;
  final Color inActiveColor;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingXS,
      ),
      height: 5,
      width: isActive ? 20 : 8,
      decoration: BoxDecoration(
        color: isActive ? activeColor : inActiveColor,
        borderRadius: const BorderRadius.all(
          Radius.circular(AppDimensions.radiusL),
        ),
      ),
    );
  }
}