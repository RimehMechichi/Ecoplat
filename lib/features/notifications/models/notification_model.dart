// lib/features/notifications/models/notification_model.dart
import 'dart:convert';

import 'package:flutter/material.dart';

enum NotificationType {
  // Customer notifications
  newProduct, // Nouveau produit ajouté (pour les clients)
  orderStatus, // Changement de statut de commande (pour les clients)
  paymentReceived, // Paiement reçu (pour les clients)
  promotion, // Promotion spéciale (pour les clients)
  // Store owner / Vendor notifications
  newOrder, // Nouvelle commande reçue (pour les vendeurs)
  orderCancelled, // Commande annulée (pour les vendeurs)
  orderCompleted, // Commande terminée (pour les vendeurs)
  productApproved, // Produit approuvé (pour les vendeurs)
  productRejected, // Produit rejeté (pour les vendeurs)
  // Common
  storeApproved, // Magasin approuvé
  storeRejected, // Magasin rejeté
  reminder, // Rappel
  system, // Notification système
}

extension NotificationTypeExtension on NotificationType {
  String get label {
    switch (this) {
      case NotificationType.newProduct:
        return 'Nouveau produit';
      case NotificationType.newOrder:
        return 'Nouvelle commande';
      case NotificationType.orderStatus:
        return 'Statut de commande';
      case NotificationType.paymentReceived:
        return 'Paiement reçu';
      case NotificationType.storeApproved:
        return 'Magasin approuvé';
      case NotificationType.storeRejected:
        return 'Magasin rejeté';
      case NotificationType.promotion:
        return 'Promotion';
      case NotificationType.reminder:
        return 'Rappel';
      case NotificationType.system:
        return 'Système';
      case NotificationType.orderCancelled:
        return 'Commande annulée';
      case NotificationType.orderCompleted:
        return 'Commande terminée';
      case NotificationType.productApproved:
        return 'Produit approuvé';
      case NotificationType.productRejected:
        return 'Produit rejeté';
    }
  }

  IconData get icon {
    switch (this) {
      case NotificationType.newProduct:
        return Icons.shopping_bag_outlined;
      case NotificationType.newOrder:
        return Icons.receipt_long_outlined;
      case NotificationType.orderStatus:
        return Icons.local_shipping_outlined;
      case NotificationType.paymentReceived:
        return Icons.payment_outlined;
      case NotificationType.storeApproved:
        return Icons.check_circle_outline;
      case NotificationType.storeRejected:
        return Icons.cancel_outlined;
      case NotificationType.promotion:
        return Icons.local_offer_outlined;
      case NotificationType.reminder:
        return Icons.alarm_outlined;
      case NotificationType.system:
        return Icons.notifications_outlined;
      case NotificationType.orderCancelled:
        return Icons.cancel_outlined;
      case NotificationType.orderCompleted:
        return Icons.check_circle_outline;
      case NotificationType.productApproved:
        return Icons.thumb_up_outlined;
      case NotificationType.productRejected:
        return Icons.thumb_down_outlined;
    }
  }

  Color get color {
    switch (this) {
      case NotificationType.newProduct:
        return Colors.blue;
      case NotificationType.newOrder:
        return Colors.orange;
      case NotificationType.orderStatus:
        return Colors.purple;
      case NotificationType.paymentReceived:
        return Colors.green;
      case NotificationType.storeApproved:
        return Colors.green;
      case NotificationType.storeRejected:
        return Colors.red;
      case NotificationType.promotion:
        return Colors.pink;
      case NotificationType.reminder:
        return Colors.amber;
      case NotificationType.system:
        return Colors.grey;
      case NotificationType.orderCancelled:
        return Colors.red;
      case NotificationType.orderCompleted:
        return Colors.green;
      case NotificationType.productApproved:
        return Colors.green;
      case NotificationType.productRejected:
        return Colors.red;
    }
  }

  // Determine if notification is for customer
  bool get isForCustomer {
    switch (this) {
      case NotificationType.newProduct:
      case NotificationType.orderStatus:
      case NotificationType.paymentReceived:
      case NotificationType.promotion:
        return true;
      default:
        return false;
    }
  }

  // Determine if notification is for vendor
  bool get isForVendor {
    switch (this) {
      case NotificationType.newOrder:
      case NotificationType.orderCancelled:
      case NotificationType.orderCompleted:
      case NotificationType.productApproved:
      case NotificationType.productRejected:
        return true;
      default:
        return false;
    }
  }
}

class NotificationModel {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final String? imageUrl;
  final Map<String, dynamic>?
  data; // Données supplémentaires (productId, orderId, etc.)
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;
  final String? targetUserId; // ID de l'utilisateur cible
  final String? targetUserType; // 'customer' ou 'vendor'

  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.imageUrl,
    this.data,
    this.isRead = false,
    required this.createdAt,
    this.readAt,
    this.targetUserId,
    this.targetUserType,
  });

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} mois';
    } else if (difference.inDays > 7) {
      return '${(difference.inDays / 7).floor()} sem';
    } else if (difference.inDays > 1) {
      return '${difference.inDays} j';
    } else if (difference.inHours > 1) {
      return '${difference.inHours} h';
    } else if (difference.inMinutes > 1) {
      return '${difference.inMinutes} min';
    } else {
      return 'à l\'instant';
    }
  }

  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year} à ${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  NotificationModel copyWith({
    String? id,
    NotificationType? type,
    String? title,
    String? body,
    String? imageUrl,
    Map<String, dynamic>? data,
    bool? isRead,
    DateTime? createdAt,
    DateTime? readAt,
    String? targetUserId,
    String? targetUserType,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      imageUrl: imageUrl ?? this.imageUrl,
      data: data ?? this.data,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      targetUserId: targetUserId ?? this.targetUserId,
      targetUserType: targetUserType ?? this.targetUserType,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'title': title,
    'body': body,
    'imageUrl': imageUrl,
    'data': data,
    'isRead': isRead,
    'createdAt': createdAt.toIso8601String(),
    'readAt': readAt?.toIso8601String(),
    'targetUserId': targetUserId,
    'targetUserType': targetUserType,
  };

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.toLowerCase();
      return normalized == 'true' || normalized == '1';
    }
    return false;
  }

  static Map<String, dynamic>? _parseData(dynamic value) {
    if (value == null) return null;
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is String && value.isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final typeValue = (json['type'] ?? 'system').toString();
    final idValue = (json['id'] ?? json['notificationId'] ?? json['_id'] ?? '')
        .toString();

    return NotificationModel(
      id: idValue.isNotEmpty
          ? idValue
          : DateTime.now().microsecondsSinceEpoch.toString(),
      type: NotificationType.values.firstWhere(
        (e) => e.name == typeValue,
        orElse: () => NotificationType.system,
      ),
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? json['message'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? json['image_url'])?.toString(),
      data: _parseData(json['data']),
      isRead: _parseBool(json['isRead'] ?? json['is_read'] ?? json['read']),
      createdAt: _parseDate(
        json['createdAt'] ?? json['created_at'] ?? json['date'],
      ),
      readAt: json['readAt'] != null || json['read_at'] != null
          ? _parseDate(json['readAt'] ?? json['read_at'])
          : null,
      targetUserId: (json['targetUserId'] ?? json['target_user_id'])
          ?.toString(),
      targetUserType: (json['targetUserType'] ?? json['target_user_type'])
          ?.toString(),
    );
  }
}
