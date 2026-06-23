import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/core.dart';
import '../notifications.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationsProvider);
    final authState = ref.watch(signInControllerProvider);

  final isVendor = authState.authResponse?.hasStore ?? false;
    final userType = isVendor ? 'vendor' : 'customer';

    final notifier = ref.read(notificationsProvider.notifier);
    final notifications = isVendor
        ? notifier.getVendorNotifications()
        : notifier.getCustomerNotifications();

    final isLoading = state.isLoading;
    final unreadCount = notifications.where((n) => !n.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isVendor ? 'Notifications vendeur' : 'Notifications',
          style: AppTextStyles.headline5,
        ),
        centerTitle: true,
        actions: [
          if (notifications.isNotEmpty) ...[
            if (unreadCount > 0)
              IconButton(
                icon: const Icon(Icons.done_all),
                onPressed: () => _markAllAsRead(),
                tooltip: 'Tout marquer comme lu',
              ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _clearAll(),
              tooltip: 'Supprimer toutes',
            ),
          ],
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
              ? _buildEmptyState(userType)
              : Column(
                  children: [
                    const NotificationFilter(),
                    Expanded(
                      child: ListView.builder(
                        padding:
                            const EdgeInsets.all(AppDimensions.paddingM),
                        itemCount: notifications.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: NotificationCard(
                              notification: notifications[index],
                              onTap: () =>
                                  _handleTap(notifications[index]),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildEmptyState(String userType) {
    final message = userType == 'vendor'
        ? 'Vous n\'avez aucune notification de commande'
        : 'Vous n\'avez aucune notification pour le moment';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 80,
              color: AppColors.primary.withValues(alpha: 0.3),
            ),
            const SizedBox(height: AppDimensions.paddingL),
            Text(
              'Aucune notification',
              style: AppTextStyles.headline6,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.paddingS),
            Text(
              message,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _markAllAsRead() async {
    await ref.read(notificationsProvider.notifier).markAllAsRead();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Toutes les notifications ont ete marquees comme lues'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _clearAll() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer toutes les notifications'),
        content: const Text(
            'Etes-vous sur de vouloir supprimer toutes vos notifications ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(notificationsProvider.notifier)
                  .clearAllNotifications();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content:
                      Text('Toutes les notifications ont ete supprimees'),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Supprimer tout'),
          ),
        ],
      ),
    );
  }

  void _handleTap(NotificationModel notification) {
    switch (notification.type) {
      case NotificationType.newProduct:
        final productId = notification.data?['productId'];
        if (productId != null) {
          // Navigator.pushNamed(context, '/product-details', arguments: productId);
        }
        break;
      case NotificationType.newOrder:
      case NotificationType.orderStatus:
      case NotificationType.orderCancelled:
      case NotificationType.orderCompleted:
        final orderId = notification.data?['orderId'];
        if (orderId != null) {
          // Navigator.pushNamed(context, '/order-details', arguments: orderId);
        }
        break;
      case NotificationType.paymentReceived:
        final orderId = notification.data?['orderId'];
        if (orderId != null) {
          // Navigator.pushNamed(context, '/order-details', arguments: orderId);
        }
        break;
      case NotificationType.promotion:
        // Navigator.pushNamed(context, '/promotions');
        break;
      default:
        break;
    }
  }
}