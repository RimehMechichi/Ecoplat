import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/auth_local_storage.dart';
import '../features/notifications/models/notification_model.dart';

class NotificationService {
  static bool _remoteNotificationsUnavailable = false;

  final Ref ref;
  final String? apiUrl;   

  NotificationService(this.ref, {this.apiUrl});

  String? get _normalizedApiUrl {
    final value = apiUrl?.trim();
    if (value == null || value.isEmpty) return null;
    return value.endsWith('/') ? value.substring(0, value.length - 1) : value;
  }

  bool _isMissingRoute(http.Response response) {
    return response.statusCode == 404 &&
        response.body.contains('rest_no_route');
  }

  Future<void> _createNotification({
    String? token,
    required NotificationType type,
    required String title,
    required String body,
    required String targetUserType,
    String? targetUserId,
    Map<String, dynamic>? data,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      title: title,
      body: body,
      data: data,
      isRead: false,
      createdAt: DateTime.now(),
      targetUserId: targetUserId,
      targetUserType: targetUserType,
    );

    await _saveLocalNotification(notification);
    await _sendRemoteNotification(notification: notification, token: token);
  }

  Future<void> _saveLocalNotification(NotificationModel notification) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppConstants.notificationsStorageKey);
      final existing = <NotificationModel>[];

      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          existing.addAll(
            decoded.whereType<Map>().map(
              (item) =>
                  NotificationModel.fromJson(Map<String, dynamic>.from(item)),
            ),
          );
        }
      }

      final notifications = [
        notification,
        ...existing.where((item) => item.id != notification.id),
      ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      await prefs.setString(
        AppConstants.notificationsStorageKey,
        jsonEncode(notifications.map((item) => item.toJson()).toList()),
      );
      await prefs.setInt(
        AppConstants.unreadCountKey,
        notifications.where((item) => !item.isRead).length,
      );
    } catch (e) {
      debugPrint('Local notification save error: $e');
    }
  }

  Future<void> _sendRemoteNotification({
    required NotificationModel notification,
    String? token,
  }) async {
    final baseUrl = _normalizedApiUrl;
    if (baseUrl == null || _remoteNotificationsUnavailable) return;

    final authToken = token ?? await AuthLocalStorage.getToken();
    if (authToken == null || authToken.isEmpty) return;

    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/notifications'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $authToken',
            },
            body: jsonEncode({
              'type': notification.type.name,
              'title': notification.title,
              'body': notification.body,
              'targetUserType': notification.targetUserType,
              'targetUserId': notification.targetUserId,
              'data': notification.data,
              'createdAt': notification.createdAt.toIso8601String(),
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (_isMissingRoute(response)) {
        _remoteNotificationsUnavailable = true;
        return;
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(response.body);
      }
    } catch (e) {
      debugPrint('Remote notification error: $e');
    }
  }

  Future<void> notifyCustomersNewProduct({
    String? token,
    required String productName,
    required String storeName,
    required String productId,
    required String storeId,
    String? customerId,
  }) async {
    await _createNotification(
      token: token,
      type: NotificationType.newProduct,
      title: 'Nouveau produit disponible !',
      body:
          'Le vendeur "$storeName" a ajoute un nouveau produit : "$productName"',
      targetUserType: 'customer',
      targetUserId: customerId,
      data: {'productId': productId, 'storeId': storeId},
    );
  }

  Future<void> notifyCustomerOrderStatus({
    String? token,
    required String orderId,
    required String status,
    required String statusLabel,
    String? customerId,
  }) async {
    await _createNotification(
      token: token,
      type: NotificationType.orderStatus,
      title: 'Mise a jour de votre commande',
      body: 'Votre commande #$orderId est maintenant : $statusLabel',
      targetUserType: 'customer',
      targetUserId: customerId,
      data: {'orderId': orderId, 'status': status},
    );
  }

  Future<void> notifyVendorNewOrder({
    String? token,
    required String orderId,
    required String customerName,
    required double totalAmount,
    required String vendorId,
  }) async {
    await _createNotification(
      token: token,
      type: NotificationType.newOrder,
      title: 'Nouvelle commande recue !',
      body:
          'Vous avez recu une nouvelle commande de $customerName pour ${totalAmount.toStringAsFixed(2)} DT',
      targetUserType: 'vendor',
      targetUserId: vendorId,
      data: {'orderId': orderId, 'totalAmount': totalAmount},
    );
  }

  Future<void> notifyVendorOrderCancelled({
    String? token,
    required String orderId,
    required String customerName,
    required String vendorId,
  }) async {
    await _createNotification(
      token: token,
      type: NotificationType.orderCancelled,
      title: 'Commande annulee',
      body: 'La commande de $customerName a ete annulee',
      targetUserType: 'vendor',
      targetUserId: vendorId,
      data: {'orderId': orderId},
    );
  }

  Future<void> notifyVendorOrderCompleted({
    String? token,
    required String orderId,
    required String customerName,
    required String vendorId,
  }) async {
    await _createNotification(
      token: token,
      type: NotificationType.orderCompleted,
      title: 'Commande terminee',
      body:
          'La commande #$orderId de $customerName a ete marquee comme terminee',
      targetUserType: 'vendor',
      targetUserId: vendorId,
      data: {'orderId': orderId, 'customerName': customerName},
    );
  }

  Future<void> notifyVendorPaymentReceived({
    String? token,
    required String orderId,
    required double amount,
    required String customerName,
    required String vendorId,
  }) async {
    await _createNotification(
      token: token,
      type: NotificationType.paymentReceived,
      title: 'Paiement recu !',
      body:
          'Le paiement de ${amount.toStringAsFixed(2)} TND a ete recu de $customerName pour la commande #$orderId',
      targetUserType: 'vendor',
      targetUserId: vendorId,
      data: {
        'orderId': orderId,
        'amount': amount.toStringAsFixed(2),
        'customerName': customerName,
      },
    );
  }

  Future<void> notifyVendorProductApproved({
    String? token,
    required String productName,
    required String productId,
    required String vendorId,
  }) async {
    await _createNotification(
      token: token,
      type: NotificationType.productApproved,
      title: 'Produit approuve !',
      body:
          'Votre produit "$productName" a ete approuve et est maintenant disponible',
      targetUserType: 'vendor',
      targetUserId: vendorId,
      data: {'productId': productId, 'productName': productName},
    );
  }

  Future<void> notifyVendorProductRejected({
    String? token,
    required String productName,
    required String productId,
    required String vendorId,
    String? reason,
  }) async {
    await _createNotification(
      token: token,
      type: NotificationType.productRejected,
      title: 'Produit rejete',
      body:
          'Votre produit "$productName" a ete rejete${reason != null ? ' : $reason' : ''}',
      targetUserType: 'vendor',
      targetUserId: vendorId,
      data: {
        'productId': productId,
        'productName': productName,
        'reason': reason,
      },
    );
  }

  Future<List<Map<String, dynamic>>> getMyNotifications({String? token}) async {
    final baseUrl = _normalizedApiUrl;
    if (baseUrl == null || _remoteNotificationsUnavailable) return [];

    try {
      final authToken = token ?? await AuthLocalStorage.getToken();
      if (authToken == null || authToken.isEmpty) return [];

      final response = await http
          .get(
            Uri.parse('$baseUrl/notifications/me'),
            headers: {'Authorization': 'Bearer $authToken'},
          )
          .timeout(const Duration(seconds: 8));

      if (_isMissingRoute(response)) {
        _remoteNotificationsUnavailable = true;
        return [];
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Failed to load notifications: ${response.body}');
      }

      final data = jsonDecode(response.body);
      if (data is! List) return [];

      return data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (e) {
      debugPrint('Error fetching notifications: $e');
      return [];
    }
  }

  Future<void> markAsRead({
    String? token,
    required String notificationId,
  }) async {
    final baseUrl = _normalizedApiUrl;
    if (baseUrl == null || _remoteNotificationsUnavailable) return;

    try {
      final authToken = token ?? await AuthLocalStorage.getToken();
      if (authToken == null || authToken.isEmpty) return;

      final response = await http
          .patch(
            Uri.parse('$baseUrl/notifications/$notificationId/read'),
            headers: {'Authorization': 'Bearer $authToken'},
          )
          .timeout(const Duration(seconds: 8));

      if (_isMissingRoute(response)) {
        _remoteNotificationsUnavailable = true;
        return;
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Failed to mark as read: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  Future<void> markAllAsRead({String? token}) async {
    final baseUrl = _normalizedApiUrl;
    if (baseUrl == null || _remoteNotificationsUnavailable) return;

    try {
      final authToken = token ?? await AuthLocalStorage.getToken();
      if (authToken == null || authToken.isEmpty) return;

      final response = await http
          .patch(
            Uri.parse('$baseUrl/notifications/read-all'),
            headers: {'Authorization': 'Bearer $authToken'},
          )
          .timeout(const Duration(seconds: 8));

      if (_isMissingRoute(response)) {
        _remoteNotificationsUnavailable = true;
        return;
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Failed to mark all as read: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error marking all notifications as read: $e');
    }
  }
}
