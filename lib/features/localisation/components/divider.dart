import 'package:flutter/material.dart';
import '../../../core/core.dart';

class DividerWidget extends StatelessWidget {
  const DividerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      width: 1,
      color: AppColors.primary.withValues(alpha: 0.15),
    );
  }
}