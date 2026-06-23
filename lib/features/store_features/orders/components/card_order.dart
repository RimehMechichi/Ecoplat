import 'package:ecoplat/components/status_tag.dart';
import 'package:ecoplat/core/providers/providers.dart';
import 'package:ecoplat/features/store_features/orders/models/order_vendor.dart';
import 'package:ecoplat/core/constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class CardOrder extends ConsumerWidget {
  final OrderModelForCustomer order;
  const CardOrder({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = order.currency;
    return Card(
      color: Theme.of(context).scaffoldBackgroundColor,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Commande #${order.id}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                BookingStatusTag(status: order.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Date: ${DateFormat('dd MMM yyyy, HH:mm').format(order.dateCreated)}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            // Customer info if available (Billing)
            Text(
              'Client: ${order.billing.firstName} ${order.billing.lastName}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order.lineItems.length} Articles',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                Text(
                  'Total ${order.total} DT',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (order.status != 'completed' && order.status != 'cancelled')
                  _buildCircleButton(
                    icon: Icons.autorenew,
                    color: orangeStatus,
                    onPressed: () {
                      _updateStatus(ref, context, 'processing');
                    },
                    tooltip: "Traitement",
                  ),
                const SizedBox(width: 12),
                if (order.status != 'completed' && order.status != 'cancelled')
                  _buildCircleButton(
                    icon: Icons.check,
                    color: primaryColor,
                    onPressed: () {
                      _updateStatus(ref, context, 'completed');
                    },
                    tooltip: "Terminé",
                  ),
                const SizedBox(width: 12),
                if (order.status != 'completed' && order.status != 'cancelled')
                  _buildCircleButton(
                    icon: Icons.close,
                    color: redStatus,
                    onPressed: () {
                      _updateStatus(ref, context, 'cancelled');
                    },
                    tooltip: "Annuler",
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(
    WidgetRef ref,
    BuildContext context,
    String status,
  ) async {
    final authState = ref.read(signInControllerProvider);
    final token = authState.authResponse?.token;

    if (token == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Erreur: Non authentifié')));
      return;
    }

    // Show loading or optimistic update could be here
    // For now, just call API
    await ref
    .read(vendorOrdersControllerProvider.notifier)
    .updateStatus(
      orderId: order.id,
      customerId: order.customerId.toString(),
      customerName:
          '${order.billing.firstName} ${order.billing.lastName}',
      newStatus: status,
      token: token,
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    String? tooltip,
  }) {
    return CircleAvatar(
      backgroundColor: color,
      radius: 16,
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 16),
        onPressed: onPressed,
      ),
    );
  }
}
