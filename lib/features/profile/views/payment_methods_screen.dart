import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';

class PaymentMethod {
  final String id;
  final String cardNumber;
  final String cardHolderName;
  final String expiryDate;
  final String cvv;
  final String brand; 
  bool isDefault; 

  PaymentMethod({
    required this.id,
    required this.cardNumber,
    required this.cardHolderName,
    required this.expiryDate,
    required this.cvv,
    required this.brand,
    this.isDefault = false,
  });

  // Create a copy with updated fields
  PaymentMethod copyWith({
    String? id,
    String? cardNumber,
    String? cardHolderName,
    String? expiryDate,
    String? cvv,
    String? brand,
    bool? isDefault,
  }) {
    return PaymentMethod(
      id: id ?? this.id,
      cardNumber: cardNumber ?? this.cardNumber,
      cardHolderName: cardHolderName ?? this.cardHolderName,
      expiryDate: expiryDate ?? this.expiryDate,
      cvv: cvv ?? this.cvv,
      brand: brand ?? this.brand,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  String get maskedCardNumber {
    return '•••• •••• •••• ${cardNumber.substring(cardNumber.length - 4)}';
  }
}

class PaymentMethodsScreen extends ConsumerStatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  ConsumerState<PaymentMethodsScreen> createState() =>
      _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends ConsumerState<PaymentMethodsScreen> {
  List<PaymentMethod> _paymentMethods = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
  }

  void _loadPaymentMethods() {
    // TODO: Load payment methods from API
    // Simulate loading
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _paymentMethods = [
          PaymentMethod(
            id: '1',
            cardNumber: '4532 1234 5678 9012',
            cardHolderName: 'John Doe',
            expiryDate: '12/25',
            cvv: '123',
            brand: 'Visa',
            isDefault: true,
          ),
        ];
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.paymentMethods,
          style: AppTextStyles.headline5,
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: AppColors.primary),
            onPressed: () => _showAddPaymentDialog(context),
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget(message: AppStrings.loadingPaymentMethods)
          : _paymentMethods.isEmpty
              ? EmptyStateWidget(
                  title: AppStrings.noPaymentMethods,
                  message: AppStrings.addPaymentMethod,
                  icon: Icons.credit_card_outlined,
                  buttonText: AppStrings.addPaymentMethod,
                  onButtonPressed: () => _showAddPaymentDialog(context),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(AppDimensions.paddingL),
                  itemCount: _paymentMethods.length,
                  itemBuilder: (context, index) {
                    final method = _paymentMethods[index];
                    return _buildPaymentCard(method);
                  },
                ),
    );
  }

  Widget _buildPaymentCard(PaymentMethod method) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingM),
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
                      Icons.credit_card,
                      color: AppColors.primary,
                      size: AppDimensions.iconL,
                    ),
                    const SizedBox(width: AppDimensions.paddingS),
                    Text(
                      method.brand,
                      style: AppTextStyles.headline6,
                    ),
                  ],
                ),
                if (method.isDefault)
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
            const SizedBox(height: AppDimensions.paddingS),
            Text(
              method.maskedCardNumber,
              style: AppTextStyles.bodyLarge,
            ),
            const SizedBox(height: AppDimensions.paddingXS),
            Text(
              '${AppStrings.cardHolder}: ${method.cardHolderName}',
              style: AppTextStyles.bodySmall,
            ),
            Text(
              '${AppStrings.expiryDate}: ${method.expiryDate}',
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: AppDimensions.paddingM),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!method.isDefault)
                  TextButton(
                    onPressed: () => _setDefaultPayment(method),
                    child: Text(
                      AppStrings.setDefault,
                      style: AppTextStyles.buttonMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                const SizedBox(width: AppDimensions.paddingS),
                TextButton(
                  onPressed: () => _showEditPaymentDialog(context, method),
                  child: Text(
                    AppStrings.edit,
                    style: AppTextStyles.buttonMedium.copyWith(
                      color: AppColors.info,
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingS),
                TextButton(
                  onPressed: () => _deletePaymentMethod(method),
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

  void _showAddPaymentDialog(BuildContext context) {
    // TODO: Implement add payment method dialog
    SnackbarService.showInfo(
      context,
      'Add payment method feature coming soon!',
    );
  }

  void _showEditPaymentDialog(BuildContext context, PaymentMethod method) {
    // TODO: Implement edit payment method dialog
    SnackbarService.showInfo(
      context,
      'Edit payment method feature coming soon!',
    );
  }

  void _setDefaultPayment(PaymentMethod method) {
    setState(() {
      // Create new list with updated default status
      _paymentMethods = _paymentMethods.map((m) {
        return m.copyWith(isDefault: m.id == method.id);
      }).toList();
    });
    SnackbarService.showSuccess(
      context,
      '${AppStrings.defaultPayment} set to ${method.maskedCardNumber}',
    );
  }

  void _deletePaymentMethod(PaymentMethod method) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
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
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppStrings.cancel,
              style: AppTextStyles.buttonMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _paymentMethods.remove(method);
              });
              Navigator.pop(context);
              SnackbarService.showSuccess(
                context,
                AppStrings.paymentMethodDeleted,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }
}