import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../features/notifications/models/notification_model.dart';
import '../features/notifications/states/notifications_state.dart';
import 'constants/app_constants.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../services/notification_service.dart';

class NotificationsNotifier extends StateNotifier<NotificationsState> {
  final NotificationService? _notificationService;

  NotificationsNotifier([this._notificationService])
    : super(const NotificationsState()) {
    _loadNotifications();
  }

  // ── Load ──
  Future<void> _loadNotifications() async {
    try {
      state = state.copyWith(isLoading: true);

      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppConstants.notificationsStorageKey);

      final localNotifications = <NotificationModel>[];

      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(raw);
        localNotifications.addAll(
          decoded
              .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      }

      final remoteNotifications = await _loadRemoteNotifications();
      final notifications = _mergeNotifications(
        localNotifications,
        remoteNotifications,
      )..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      if (notifications.isNotEmpty) {
        state = state.copyWith(
          notifications: notifications,
          isLoading: false,
          unreadCount: notifications.where((n) => !n.isRead).length,
        );
        await _save();
      } else {
        // Sample notifications for testing
        final samples = _getSampleNotifications();
        state = state.copyWith(
          notifications: samples,
          isLoading: false,
          unreadCount: samples.where((n) => !n.isRead).length,
        );
        await _save();
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur de chargement des notifications',
      );
    }
  }

  Future<List<NotificationModel>> _loadRemoteNotifications() async {
    try {
      final rawNotifications =
          await _notificationService?.getMyNotifications() ?? [];
      return rawNotifications.map(NotificationModel.fromJson).toList();
    } catch (e) {
      return [];
    }
  }

  List<NotificationModel> _mergeNotifications(
    List<NotificationModel> localNotifications,
    List<NotificationModel> remoteNotifications,
  ) {
    final byId = <String, NotificationModel>{};
    for (final notification in localNotifications) {
      byId[notification.id] = notification;
    }
    for (final notification in remoteNotifications) {
      byId[notification.id] = notification;
    }
    return byId.values.toList();
  }

  // ── Save ──
  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(
        state.notifications.map((n) => n.toJson()).toList(),
      );
      await prefs.setString(AppConstants.notificationsStorageKey, jsonString);
      await prefs.setInt(AppConstants.unreadCountKey, state.unreadCount);
    } catch (e) {
      // Silent fail
    }
  }

  // ── Sample Data ──
  List<NotificationModel> _getSampleNotifications() {
    final now = DateTime.now();
    return [
      // Customer notifications
      NotificationModel(
        id: '1',
        type: NotificationType.newProduct,
        title: 'Nouveau produit disponible !',
        body:
            'Le vendeur "Bio Tunis" a ajouté un nouveau produit : "Huile d\'olive bio"',
        imageUrl: null,
        data: {'productId': '123', 'storeId': '456'},
        isRead: false,
        createdAt: now.subtract(const Duration(minutes: 5)),
        targetUserType: 'customer',
      ),
      NotificationModel(
        id: '3',
        type: NotificationType.orderStatus,
        title: 'Statut de commande mis à jour',
        body: 'Votre commande #ORD-2024-002 est maintenant en préparation',
        imageUrl: null,
        data: {'orderId': 'ORD-2024-002', 'status': 'processing'},
        isRead: true,
        createdAt: now.subtract(const Duration(hours: 3)),
        targetUserType: 'customer',
      ),
      NotificationModel(
        id: '5',
        type: NotificationType.promotion,
        title: 'Promotion spéciale !',
        body:
            'Profitez de 20% de réduction sur tous les produits bio jusqu\'à la fin du mois',
        imageUrl: null,
        data: {'promoCode': 'BIO20'},
        isRead: false,
        createdAt: now.subtract(const Duration(days: 2)),
        targetUserType: 'customer',
      ),

      // Vendor notifications
      NotificationModel(
        id: '2',
        type: NotificationType.newOrder,
        title: 'Nouvelle commande reçue !',
        body:
            'Vous avez reçu une nouvelle commande #ORD-2024-001 de Ahmed Ben Ali pour 45.00 TND',
        imageUrl: null,
        data: {
          'orderId': 'ORD-2024-001',
          'customerName': 'Ahmed Ben Ali',
          'totalAmount': '45.00',
        },
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 1)),
        targetUserType: 'vendor',
      ),
      NotificationModel(
        id: '4',
        type: NotificationType.paymentReceived,
        title: 'Paiement reçu',
        body:
            'Le paiement de 45.00 TND a été reçu pour la commande #ORD-2024-001',
        imageUrl: null,
        data: {'orderId': 'ORD-2024-001', 'amount': '45.00'},
        isRead: true,
        createdAt: now.subtract(const Duration(days: 1)),
        targetUserType: 'vendor',
      ),
    ];
  }

  // ── CRUD ──

  // Ajouter une notification
  Future<void> addNotification(NotificationModel notification) async {
    try {
      final updated = [notification, ...state.notifications];

      state = state.copyWith(
        notifications: updated,
        unreadCount: state.unreadCount + (notification.isRead ? 0 : 1),
      );

      await _save();
    } catch (e) {
      // Handle error
    }
  }

  // ── CUSTOMER NOTIFICATIONS ──

  // Notification pour un nouveau produit (pour les clients)
  Future<void> notifyCustomersNewProduct({
    required String productName,
    required String storeName,
    required String productId,
    required String storeId,
    String? customerId,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.newProduct,
      title: 'Nouveau produit disponible !',
      body:
          'Le vendeur "$storeName" a ajouté un nouveau produit : "$productName"',
      data: {'productId': productId, 'storeId': storeId},
      isRead: false,
      createdAt: DateTime.now(),
      targetUserId: customerId,
      targetUserType: 'customer',
    );
    await addNotification(notification);
  }

  // Notification pour changement de statut de commande (pour les clients)
  Future<void> notifyCustomerOrderStatus({
    required String orderId,
    required String status,
    required String statusLabel,
    String? customerId,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.orderStatus,
      title: 'Statut de commande mis à jour',
      body: 'Votre commande #$orderId est maintenant $statusLabel',
      data: {'orderId': orderId, 'status': status},
      isRead: false,
      createdAt: DateTime.now(),
      targetUserId: customerId,
      targetUserType: 'customer',
    );
    await addNotification(notification);
  }

  // ── VENDOR NOTIFICATIONS ──

  // Notification pour nouvelle commande (pour les vendeurs)
  Future<void> notifyVendorNewOrder({
    required String orderId,
    required String customerName,
    required double totalAmount,
    required String vendorId,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.newOrder,
      title: 'Nouvelle commande reçue !',
      body:
          'Vous avez reçu une nouvelle commande #$orderId de $customerName pour ${totalAmount.toStringAsFixed(2)} TND',
      data: {
        'orderId': orderId,
        'customerName': customerName,
        'totalAmount': totalAmount,
      },
      isRead: false,
      createdAt: DateTime.now(),
      targetUserId: vendorId,
      targetUserType: 'vendor',
    );
    await addNotification(notification);
  }

  // Notification pour commande annulée (pour les vendeurs)
  Future<void> notifyVendorOrderCancelled({
    required String orderId,
    required String customerName,
    required String vendorId,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.orderCancelled,
      title: 'Commande annulée',
      body: 'La commande #$orderId de $customerName a été annulée',
      data: {'orderId': orderId, 'customerName': customerName},
      isRead: false,
      createdAt: DateTime.now(),
      targetUserId: vendorId,
      targetUserType: 'vendor',
    );
    await addNotification(notification);
  }

  // Notification pour commande terminée (pour les vendeurs)
  Future<void> notifyVendorOrderCompleted({
    required String orderId,
    required String customerName,
    required String vendorId,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.orderCompleted,
      title: 'Commande terminée',
      body:
          'La commande #$orderId de $customerName a été marquée comme terminée',
      data: {'orderId': orderId, 'customerName': customerName},
      isRead: false,
      createdAt: DateTime.now(),
      targetUserId: vendorId,
      targetUserType: 'vendor',
    );
    await addNotification(notification);
  }

  // Notification pour paiement reçu (pour les vendeurs)
  Future<void> notifyVendorPaymentReceived({
    required String orderId,
    required double amount,
    required String customerName,
    required String vendorId,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.paymentReceived,
      title: 'Paiement reçu !',
      body:
          'Le paiement de ${amount.toStringAsFixed(2)} TND a été reçu de $customerName pour la commande #$orderId',
      data: {
        'orderId': orderId,
        'amount': amount.toStringAsFixed(2),
        'customerName': customerName,
      },
      isRead: false,
      createdAt: DateTime.now(),
      targetUserId: vendorId,
      targetUserType: 'vendor',
    );
    await addNotification(notification);
  }

  // Notification pour produit approuvé (pour les vendeurs)
  Future<void> notifyVendorProductApproved({
    required String productName,
    required String productId,
    required String vendorId,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.productApproved,
      title: 'Produit approuvé !',
      body:
          'Votre produit "$productName" a été approuvé et est maintenant disponible',
      data: {'productId': productId, 'productName': productName},
      isRead: false,
      createdAt: DateTime.now(),
      targetUserId: vendorId,
      targetUserType: 'vendor',
    );
    await addNotification(notification);
  }

  // Notification pour produit rejeté (pour les vendeurs)
  Future<void> notifyVendorProductRejected({
    required String productName,
    required String productId,
    required String vendorId,
    String? reason,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.productRejected,
      title: 'Produit rejeté',
      body:
          'Votre produit "$productName" a été rejeté${reason != null ? ' : $reason' : ''}',
      data: {
        'productId': productId,
        'productName': productName,
        'reason': reason,
      },
      isRead: false,
      createdAt: DateTime.now(),
      targetUserId: vendorId,
      targetUserType: 'vendor',
    );
    await addNotification(notification);
  }

  // ── COMMON NOTIFICATIONS ──

  // Notification de promotion
  Future<void> notifyPromotion({
    required String title,
    required String description,
    required String promoCode,
    String? targetUserId,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.promotion,
      title: '🎉 $title',
      body: description,
      data: {'promoCode': promoCode},
      isRead: false,
      createdAt: DateTime.now(),
      targetUserId: targetUserId,
      targetUserType: 'customer',
    );
    await addNotification(notification);
  }

  // ── FILTER BY USER TYPE ──

  // Get notifications for customer
  List<NotificationModel> getCustomerNotifications() {
    return state.notifications
        .where(
          (n) =>
              n.targetUserType == 'customer' ||
              n.targetUserType == null, // Fallback for old notifications
        )
        .toList();
  }

  // Get notifications for vendor
  List<NotificationModel> getVendorNotifications() {
    return state.notifications
        .where((n) => n.targetUserType == 'vendor')
        .toList();
  }

  // Get notifications filtered by user type
  List<NotificationModel> getNotificationsForUserType(String userType) {
    if (userType == 'vendor') {
      return getVendorNotifications();
    }
    return getCustomerNotifications();
  }

  // ── Mark as read ──
  Future<void> markAsRead(String id) async {
    try {
      final updated = state.notifications.map((n) {
        if (n.id == id && !n.isRead) {
          return n.copyWith(isRead: true, readAt: DateTime.now());
        }
        return n;
      }).toList();

      final unreadCount = updated.where((n) => !n.isRead).length;

      state = state.copyWith(notifications: updated, unreadCount: unreadCount);

      await _save();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final updated = state.notifications.map((n) {
        return n.copyWith(isRead: true, readAt: DateTime.now());
      }).toList();

      state = state.copyWith(notifications: updated, unreadCount: 0);

      await _save();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> deleteNotification(String id) async {
    try {
      final updated = state.notifications.where((n) => n.id != id).toList();

      final unreadCount = updated.where((n) => !n.isRead).length;

      state = state.copyWith(notifications: updated, unreadCount: unreadCount);

      await _save();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> clearAllNotifications() async {
    try {
      state = state.copyWith(notifications: [], unreadCount: 0);
      await _save();
    } catch (e) {
      // Handle error
    }
  }

  void filterByType(NotificationType? type) {
    state = state.copyWith(filterType: type);
  }

  void clearFilter() {
    state = state.copyWith(filterType: null);
  }
}
