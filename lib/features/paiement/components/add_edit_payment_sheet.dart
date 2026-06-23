// lib/features/payment/widgets/add_edit_payment_sheet.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/core.dart';
import '../models/payment_method_model.dart';
import '../../../core/providers/payment_methods_provider.dart';

class AddEditPaymentSheet extends StatefulWidget {
  final WidgetRef ref;
  final PaymentMethodModel? existing;

  const AddEditPaymentSheet({
    super.key,
    required this.ref,
    this.existing,
  });

  @override
  State<AddEditPaymentSheet> createState() => _AddEditPaymentSheetState();
}

class _AddEditPaymentSheetState extends State<AddEditPaymentSheet> {
  final _nameCtrl = TextEditingController();
  final _last4Ctrl = TextEditingController();
  final _monthCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  String _brand = 'Visa';
  bool _saving = false;
  String? _errorMessage;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final m = widget.existing!;
      _nameCtrl.text = m.cardHolderName;
      _last4Ctrl.text = m.last4;
      _monthCtrl.text = m.expiryMonth;
      _yearCtrl.text = m.expiryYear;
      _brand = m.brand;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _last4Ctrl.dispose();
    _monthCtrl.dispose();
    _yearCtrl.dispose();
    super.dispose();
  }

  bool _validateFields() {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Le nom du titulaire est requis');
      return false;
    }

    final last4 = _last4Ctrl.text.trim();
    if (last4.length != 4 || !RegExp(r'^\d{4}$').hasMatch(last4)) {
      setState(() => _errorMessage = 'Les 4 derniers chiffres sont requis (ex: 1234)');
      return false;
    }

    final month = _monthCtrl.text.trim();
    if (!PaymentMethodValidator.isValidExpiryMonth(month)) {
      setState(() => _errorMessage = 'Mois invalide (01-12)');
      return false;
    }

    final year = _yearCtrl.text.trim();
    if (!PaymentMethodValidator.isValidExpiryYear(year)) {
      setState(() => _errorMessage = 'Année invalide (ex: 25 pour 2025)');
      return false;
    }

    if (!PaymentMethodValidator.isNotExpired(month, year)) {
      setState(() => _errorMessage = 'Cette carte a expiré');
      return false;
    }

    setState(() => _errorMessage = null);
    return true;
  }

  Future<void> _save() async {
    if (!_validateFields()) return;

    setState(() => _saving = true);

    try {
      final notifier = widget.ref.read(paymentMethodsProvider.notifier);

      if (_isEdit) {
        await notifier.update(widget.existing!.copyWith(
          cardHolderName: _nameCtrl.text.trim(),
          last4: _last4Ctrl.text.trim(),
          expiryMonth: _monthCtrl.text.trim(),
          expiryYear: _yearCtrl.text.trim(),
          brand: _brand,
        ));

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.paymentMethodUpdated),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        await notifier.add(PaymentMethodModel(
          id: const Uuid().v4(),
          last4: _last4Ctrl.text.trim(),
          cardHolderName: _nameCtrl.text.trim(),
          expiryMonth: _monthCtrl.text.trim(),
          expiryYear: _yearCtrl.text.trim(),
          brand: _brand,
          cardType: 'credit',
          createdAt: DateTime.now(),
        ));

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.paymentMethodAdded),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() {
        _saving = false;
        _errorMessage = 'Une erreur est survenue. Veuillez réessayer.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isEdit ? AppStrings.editPaymentMethod : AppStrings.addPaymentMethod,
                style: AppTextStyles.headline6,
              ),
              IconButton(
                icon: Icon(
                  Icons.close,
                  color: AppColors.textSecondary,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.paddingM),

          // Error message
          if (_errorMessage != null)
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingS),
              margin: const EdgeInsets.only(bottom: AppDimensions.paddingM),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppDimensions.radiusS),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: AppColors.error,
                    size: AppDimensions.iconS,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Card holder name
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Nom du titulaire',
              hintText: 'Ahmed Ben Ali',
              border: OutlineInputBorder(),
            ),
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: AppDimensions.paddingM),

          // Last 4 digits
          TextField(
            controller: _last4Ctrl,
            decoration: const InputDecoration(
              labelText: '4 derniers chiffres',
              hintText: '1234',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            maxLength: 4,
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: AppDimensions.paddingM),

          // Expiry date row
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _monthCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Mois (MM)',
                    hintText: '12',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 2,
                  style: AppTextStyles.bodyMedium,
                ),
              ),
              const SizedBox(width: AppDimensions.paddingM),
              Expanded(
                child: TextField(
                  controller: _yearCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Année (YY)',
                    hintText: '25',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 2,
                  style: AppTextStyles.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.paddingM),

          // Brand dropdown
          DropdownButtonFormField<String>(
            value: _brand,
            decoration: const InputDecoration(
              labelText: 'Type de carte',
              border: OutlineInputBorder(),
            ),
            items: ['Visa', 'Mastercard', 'Amex', 'Dinar']
                .map((b) => DropdownMenuItem(
                      value: b,
                      child: Text(b, style: AppTextStyles.bodyMedium),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _brand = v!),
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: AppDimensions.paddingL),

          // Save button
          ElevatedButton(
            onPressed: _saving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusS),
              ),
            ),
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    _isEdit ? AppStrings.saveChanges : AppStrings.addPaymentMethod,
                    style: AppTextStyles.buttonLarge,
                  ),
          ),
          const SizedBox(height: AppDimensions.paddingM),
        ],
      ),
    );
  }
}