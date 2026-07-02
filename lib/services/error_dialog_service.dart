import 'package:flutter/material.dart';
import '../core/core.dart';


class ErrorDialogService {
  static Future<void> showErrorDialog(
    BuildContext context, {
    required String message,
    String? title,
    String? buttonText,
    VoidCallback? onRetry,
    bool showRetry = false,
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: AppColors.error,
              size: 28,
            ),
            const SizedBox(width: 12),
            Text(
              title ?? AppStrings.error,
              style: AppTextStyles.headline6.copyWith(
                color: AppColors.error,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: AppTextStyles.bodyMedium,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              buttonText ?? AppStrings.close,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          if (showRetry && onRetry != null)
            CustomButton(
              text: AppStrings.retry,
              onPressed: () {
                Navigator.pop(context);
                onRetry();
              },
              backgroundColor: AppColors.primary,
              textColor: AppColors.surface,
              isFullWidth: false,
              width: 100,
            ),
        ],
      ),
    );
  }

  static Future<void> showErrorSnackBar(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 4),
  }) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.error,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  static Future<void> showSuccessDialog(
    BuildContext context, {
    required String message,
    String? title,
    VoidCallback? onConfirm,
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              color: AppColors.success,
              size: 28,
            ),
            const SizedBox(width: 12),
            Text(
              title ?? AppStrings.success,
              style: AppTextStyles.headline6.copyWith(
                color: AppColors.success,
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          CustomButton(
            text: AppStrings.confirm,
            onPressed: () {
              Navigator.pop(context);
              if (onConfirm != null) onConfirm();
            },
            backgroundColor: AppColors.primary,
            textColor: AppColors.surface,
            isFullWidth: false,
            width: 120,
          ),
        ],
      ),
    );
  }

  static Future<void> showLoadingDialog(
    BuildContext context, {
    String? message,
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
            if (message != null) ...[
              const SizedBox(height: 16),
              Text(
                message,
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}