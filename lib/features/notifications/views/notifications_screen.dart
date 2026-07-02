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
          isVendor ? AppStrings.vendorNotifications : AppStrings.notifications,
          style: AppTextStyles.headline5,
        ),
        centerTitle: true,
        actions: [
          if (notifications.isNotEmpty) ...[
            if (unreadCount > 0)
              IconButton(
                icon: const Icon(Icons.done_all),
                onPressed: () => _markAllAsRead(),
                tooltip: AppStrings.markAllAsRead,
              ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _clearAll(),
              tooltip: AppStrings.deleteAllNotifications,
            ),
          ],
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            )
          : notifications.isEmpty
              ? _buildEmptyState(userType)
              : Column(
                  children: [
                    const NotificationFilter(),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(AppDimensions.paddingM),
                        itemCount: notifications.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(
                                bottom: AppDimensions.paddingS),
                            child: NotificationCard(
                              notification: notifications[index],
                              onTap: () => _handleTap(notifications[index]),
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
        ? AppStrings.noVendorNotifications
        : AppStrings.noNotifications;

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
              AppStrings.noNotificationsTitle,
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
    try {
      await ref.read(notificationsProvider.notifier).markAllAsRead();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.allNotificationsMarkedAsRead),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.error}: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            ),
          ),
        );
      }
    }
  }

  void _clearAll() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        ),
        title: Text(
          AppStrings.deleteAllNotifications,
          style: AppTextStyles.headline6.copyWith(
            color: AppColors.error,
          ),
        ),
        content: Text(
          AppStrings.deleteAllNotificationsConfirm,
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              AppStrings.cancel,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(notificationsProvider.notifier)
                  .clearAllNotifications();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppStrings.allNotificationsDeleted),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusS),
              ),
            ),
            child: Text(
              AppStrings.deleteAll,
              style: AppTextStyles.buttonMedium.copyWith(
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleTap(NotificationModel notification) {
    // Mark as read when tapped
    ref.read(notificationsProvider.notifier).markAsRead(notification.id);

    switch (notification.type) {
      case NotificationType.newProduct:
        final productId = notification.data?['productId'];
        if (productId != null) {
          // Navigate to product details
          // Navigator.pushNamed(context, '/product-details', arguments: productId);
        }
        break;
      case NotificationType.newOrder:
      case NotificationType.orderStatus:
      case NotificationType.orderCancelled:
      case NotificationType.orderCompleted:
        final orderId = notification.data?['orderId'];
        if (orderId != null) {
          // Navigate to order details
          // Navigator.pushNamed(context, '/order-details', arguments: orderId);
        }
        break;
      case NotificationType.paymentReceived:
        final orderId = notification.data?['orderId'];
        if (orderId != null) {
          // Navigate to order details
          // Navigator.pushNamed(context, '/order-details', arguments: orderId);
        }
        break;
      case NotificationType.promotion:
        // Navigate to promotions
        // Navigator.pushNamed(context, '/promotions');
        break;
      default:
        break;
    }
  }
}