// lib/features/payment/widgets/payment_card.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/core.dart';
import '../models/payment_method_model.dart';
import '../../../core/providers/payment_methods_provider.dart';
import 'add_edit_payment_sheet.dart';

class PaymentCard extends ConsumerWidget {
  final PaymentMethodModel method;

  const PaymentCard({
    super.key,
    required this.method,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(paymentMethodsProvider.notifier);
    final isExpired = method.isExpired;

    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingM),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        side: BorderSide(
          color: method.isDefault ? AppColors.primary : AppColors.border,
          width: method.isDefault ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      method.brandIcon,
                      color: AppColors.primary,
                      size: AppDimensions.iconL,
                    ),
                    const SizedBox(width: AppDimensions.paddingS),
                    Text(
                      method.displayBrand,
                      style: AppTextStyles.headline6,
                    ),
                  ],
                ),
                Row(
                  children: [
                    if (isExpired)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.paddingS,
                          vertical: AppDimensions.paddingXS,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius:
                              BorderRadius.circular(AppDimensions.radiusS),
                        ),
                        child: Text(
                          'Expirée',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    if (method.isDefault && !isExpired)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.paddingS,
                          vertical: AppDimensions.paddingXS,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius:
                              BorderRadius.circular(AppDimensions.radiusS),
                        ),
                        child: Text(
                          AppStrings.defaultPayment,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingS),
            Text(
              method.maskedCardNumber,
              style: AppTextStyles.bodyLarge,
            ),
            const SizedBox(height: AppDimensions.paddingXS),
            Row(
              children: [
                Icon(
                  Icons.person_outline,
                  size: AppDimensions.iconS,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  method.cardHolderName,
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(width: AppDimensions.paddingM),
                Icon(
                  Icons.calendar_today,
                  size: AppDimensions.iconS,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  method.expiryDate,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isExpired ? AppColors.error : AppColors.textSecondary,
                    fontWeight: isExpired ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingM),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!method.isDefault && !isExpired)
                  TextButton(
                    onPressed: () => notifier.setDefault(method.id),
                    child: Text(
                      AppStrings.setDefault,
                      style: AppTextStyles.buttonMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                if (!isExpired)
                  TextButton(
                    onPressed: () => _showEditSheet(context, ref, method),
                    child: Text(
                      AppStrings.edit,
                      style: AppTextStyles.buttonMedium.copyWith(
                        color: AppColors.info,
                      ),
                    ),
                  ),
                TextButton(
                  onPressed: () => _confirmDelete(context, notifier, method),
                  child: Text(
                    AppStrings.delete,
                    style: AppTextStyles.buttonMedium.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEditSheet(
    BuildContext context,
    WidgetRef ref,
    PaymentMethodModel method,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AddEditPaymentSheet(
          ref: ref,
          existing: method,
        ),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    PaymentMethodsNotifier notifier,
    PaymentMethodModel method,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          AppStrings.confirmDelete,
          style: AppTextStyles.headline6,
        ),
        content: Text(
          '${AppStrings.confirmDeletePaymentMessage} ${method.maskedCardNumber}?',
          style: AppTextStyles.bodyMedium,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              AppStrings.cancel,
              style: AppTextStyles.buttonMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              notifier.delete(method.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppStrings.paymentMethodDeleted),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusS),
              ),
            ),
            child: Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }
}