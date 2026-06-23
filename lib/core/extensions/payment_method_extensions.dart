// lib/features/paiement/extensions/payment_method_extensions.dart
import 'package:flutter/material.dart';
import '../../features/paiement/models/payment_method_model.dart';

extension PaymentMethodUI on PaymentMethodModel {
  IconData get brandIcon {
    switch (brand.toLowerCase()) {
      case 'visa':
        return Icons.credit_card;
      case 'mastercard':
        return Icons.credit_card;
      case 'amex':
        return Icons.credit_card;
      default:
        return Icons.credit_card;
    }
  }
}