import 'package:flutter/material.dart';
import 'package:ecoplat/core/core.dart';

class RoundedButton extends StatelessWidget {
  const RoundedButton({
    super.key,
    required this.iconData,
    required this.press,
  });

  final IconData iconData;
  final VoidCallback press;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: AppColors.input,
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(
              Radius.circular(AppDimensions.radiusXXL),
            ),
            side: BorderSide(
              color: AppColors.textSecondary.withValues(alpha: 0.1),
            ),
          ),
        ),
        onPressed: press,
        child: Icon(
          iconData,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}