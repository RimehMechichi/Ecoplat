import 'package:flutter/material.dart';
import 'package:ecoplat/core/core.dart';

enum PaymentMethod { cashOnDelivery, online }

extension PaymentMethodExtension on PaymentMethod {
  String get title {
    switch (this) {
      case PaymentMethod.cashOnDelivery:
        return 'Paiement à la livraison';
      case PaymentMethod.online:
        return 'Paiement en ligne';
    }
  }

  String get apiValue {
    switch (this) {
      case PaymentMethod.cashOnDelivery:
        return 'cod';
      case PaymentMethod.online:
        return 'online';
    }
  }

  IconData get icon {
    switch (this) {
      case PaymentMethod.cashOnDelivery:
        return Icons.payments_outlined;
      case PaymentMethod.online:
        return Icons.credit_card_outlined;
    }
  }
}
