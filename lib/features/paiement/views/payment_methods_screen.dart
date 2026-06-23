import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/core.dart';
import '../components/widgets.dart' hide EmptyStateWidget;

class PaymentMethodsScreen extends ConsumerWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final methods = ref.watch(paymentMethodsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.paymentMethods,
          style: AppTextStyles.headline5,
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: AppColors.primary, size: AppDimensions.iconL),
            onPressed: () => _showAddSheet(context, ref),
          ),
        ],
      ),
      body: methods.isEmpty
          ? EmptyStateWidget(
              title: AppStrings.noPaymentMethods,
              message: AppStrings.addPaymentMethod,
              icon: Icons.credit_card_outlined,
              buttonText: AppStrings.addPaymentMethod,
              onButtonPressed: () => _showAddSheet(context, ref),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppDimensions.paddingL),
              itemCount: methods.length,
              itemBuilder: (context, index) => PaymentCard(method: methods[index]),
            ),
    );
  }

  void _showAddSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: AddEditPaymentSheet(ref: ref),
      ),
    );
  }
}