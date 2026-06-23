import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/core.dart';


class NotificationService {
  final Ref ref;

  NotificationService(this.ref);

  // ── CUSTOMER NOTIFICATIONS ──

  // Notifier tous les clients d'un nouveau produit
  Future<void> notifyCustomersNewProduct({
    required String productName,
    required String storeName,
    required String productId,
    required String storeId,
    String? customerId,
  }) async {
    final notifier = ref.read(notificationsProvider.notifier);
    await notifier.notifyCustomersNewProduct(
      productName: productName,
      storeName: storeName,
      productId: productId,
      storeId: storeId,
      customerId: customerId,
    );
  }

  // Notifier un client du changement de statut de sa commande
  Future<void> notifyCustomerOrderStatus({
    required String orderId,
    required String status,
    required String statusLabel,
    String? customerId,
  }) async {
    final notifier = ref.read(notificationsProvider.notifier);
    await notifier.notifyCustomerOrderStatus(
      orderId: orderId,
      status: status,
      statusLabel: statusLabel,
      customerId: customerId,
    );
  }

  // ── VENDOR NOTIFICATIONS ──

  // Notifier un vendeur d'une nouvelle commande
  Future<void> notifyVendorNewOrder({
    required String orderId,
    required String customerName,
    required double totalAmount,
    required String vendorId,
  }) async {
    final notifier = ref.read(notificationsProvider.notifier);
    await notifier.notifyVendorNewOrder(
      orderId: orderId,
      customerName: customerName,
      totalAmount: totalAmount,
      vendorId: vendorId,
    );
  }

  // Notifier un vendeur d'une commande annulée
  Future<void> notifyVendorOrderCancelled({
    required String orderId,
    required String customerName,
    required String vendorId,
  }) async {
    final notifier = ref.read(notificationsProvider.notifier);
    await notifier.notifyVendorOrderCancelled(
      orderId: orderId,
      customerName: customerName,
      vendorId: vendorId,
    );
  }

  // Notifier un vendeur d'une commande terminée
  Future<void> notifyVendorOrderCompleted({
    required String orderId,
    required String customerName,
    required String vendorId,
  }) async {
    final notifier = ref.read(notificationsProvider.notifier);
    await notifier.notifyVendorOrderCompleted(
      orderId: orderId,
      customerName: customerName,
      vendorId: vendorId,
    );
  }

  // Notifier un vendeur d'un paiement reçu
  Future<void> notifyVendorPaymentReceived({
    required String orderId,
    required double amount,
    required String customerName,
    required String vendorId,
  }) async {
    final notifier = ref.read(notificationsProvider.notifier);
    await notifier.notifyVendorPaymentReceived(
      orderId: orderId,
      amount: amount,
      customerName: customerName,
      vendorId: vendorId,
    );
  }

  // Notifier un vendeur que son produit est approuvé
  Future<void> notifyVendorProductApproved({
    required String productName,
    required String productId,
    required String vendorId,
  }) async {
    final notifier = ref.read(notificationsProvider.notifier);
    await notifier.notifyVendorProductApproved(
      productName: productName,
      productId: productId,
      vendorId: vendorId,
    );
  }

  // Notifier un vendeur que son produit est rejeté
  Future<void> notifyVendorProductRejected({
    required String productName,
    required String productId,
    required String vendorId,
    String? reason,
  }) async {
    final notifier = ref.read(notificationsProvider.notifier);
    await notifier.notifyVendorProductRejected(
      productName: productName,
      productId: productId,
      vendorId: vendorId,
      reason: reason,
    );
  }

  // ── COMMON NOTIFICATIONS ──

  // Promotion
  Future<void> notifyPromotion({
    required String title,
    required String description,
    required String promoCode,
  }) async {
    final notifier = ref.read(notificationsProvider.notifier);
    await notifier.notifyPromotion(
      title: title,
      description: description,
      promoCode: promoCode,
    );
  }
}

