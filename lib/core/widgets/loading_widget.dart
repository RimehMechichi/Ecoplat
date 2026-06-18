// lib/core/widgets/loading_widget.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../constants/app_dimensions.dart';

class LoadingWidget extends StatelessWidget {
  final String? message;
  final Color? color;
  final bool fullScreen;

  const LoadingWidget({
    super.key, 
    this.message, 
    this.color,
    this.fullScreen = true,
  });

  @override
  Widget build(BuildContext context) {
    final widget = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(
            color ?? AppColors.primary,
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: AppDimensions.paddingM),
          Text(
            message!,
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );

    if (fullScreen) {
      return Center(child: widget);
    }

    return widget;
  }
}