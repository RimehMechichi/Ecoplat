import 'dart:convert';
import 'package:flutter/material.dart'; 

class PaymentMethodModel {
  final String id;
  final String last4;
  final String cardHolderName;
  final String expiryMonth;
  final String expiryYear;
  final String brand;
  final bool isDefault;
  final String? cardType;
  final DateTime? createdAt;

  const PaymentMethodModel({
    required this.id,
    required this.last4,
    required this.cardHolderName,
    required this.expiryMonth,
    required this.expiryYear,
    required this.brand,
    this.isDefault = false,
    this.cardType,
    this.createdAt,
  });

  String get maskedCardNumber => '•••• •••• •••• $last4';
  String get expiryDate => '$expiryMonth/$expiryYear';

  bool get isExpired {
    final now = DateTime.now();
    final expiryYearInt = int.tryParse('20$expiryYear') ?? 0;
    final expiryMonthInt = int.tryParse(expiryMonth) ?? 0;

    if (expiryYearInt < now.year) return true;
    if (expiryYearInt == now.year && expiryMonthInt < now.month) return true;
    return false;
  }

  String get displayBrand {
    switch (brand.toLowerCase()) {
      case 'visa':
        return 'Visa';
      case 'mastercard':
        return 'Mastercard';
      case 'amex':
        return 'American Express';
      case 'dinar':
        return 'Carte Dinar';
      default:
        return brand;
    }
  }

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

  PaymentMethodModel copyWith({
    String? id,
    String? last4,
    String? cardHolderName,
    String? expiryMonth,
    String? expiryYear,
    String? brand,
    bool? isDefault,
    String? cardType,
    DateTime? createdAt,
  }) {
    return PaymentMethodModel(
      id: id ?? this.id,
      last4: last4 ?? this.last4,
      cardHolderName: cardHolderName ?? this.cardHolderName,
      expiryMonth: expiryMonth ?? this.expiryMonth,
      expiryYear: expiryYear ?? this.expiryYear,
      brand: brand ?? this.brand,
      isDefault: isDefault ?? this.isDefault,
      cardType: cardType ?? this.cardType,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'last4': last4,
        'cardHolderName': cardHolderName,
        'expiryMonth': expiryMonth,
        'expiryYear': expiryYear,
        'brand': brand,
        'isDefault': isDefault,
        'cardType': cardType,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['id'] as String,
      last4: json['last4'] as String,
      cardHolderName: json['cardHolderName'] as String,
      expiryMonth: json['expiryMonth'] as String,
      expiryYear: json['expiryYear'] as String,
      brand: json['brand'] as String,
      isDefault: json['isDefault'] as bool? ?? false,
      cardType: json['cardType'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  static List<PaymentMethodModel> listFromJson(String jsonStr) {
    final List<dynamic> decoded = jsonDecode(jsonStr);
    return decoded
        .map((e) => PaymentMethodModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static String listToJson(List<PaymentMethodModel> methods) {
    return jsonEncode(methods.map((m) => m.toJson()).toList());
  }
}

// Validation helper
class PaymentMethodValidator {
  static bool isValidCardNumber(String number) {
    return number.replaceAll(' ', '').length >= 8;
  }

  static bool isValidExpiryMonth(String month) {
    final monthInt = int.tryParse(month);
    return monthInt != null && monthInt >= 1 && monthInt <= 12;
  }

  static bool isValidExpiryYear(String year) {
    final yearInt = int.tryParse(year);
    return yearInt != null && yearInt >= 0 && yearInt <= 99;
  }

  static bool isNotExpired(String month, String year) {
    final now = DateTime.now();
    final yearInt = int.tryParse('20$year') ?? 0;
    final monthInt = int.tryParse(month) ?? 0;

    if (yearInt < now.year) return false;
    if (yearInt == now.year && monthInt < now.month) return false;
    return true;
  }
}