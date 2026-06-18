import 'package:ecoplat/core/constants/constants.dart';
import 'package:flutter/material.dart';

class BookingStatusTag extends StatelessWidget {
  final String status;

  const BookingStatusTag({super.key, required this.status});

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'on-hold':
        return orangeStatus;
      case 'processing':
      case 'confirmed':
        return primaryColor;
      case 'completed':
        return Colors.green;
      case 'cancelled':
      case 'failed':
        return redStatus;
      case 'refunded':
      case 'trash':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'En attente';
      case 'processing':
        return 'En cours';
      case 'on-hold':
        return 'En pause';
      case 'completed':
        return 'Terminé';
      case 'cancelled':
        return 'Annulé';
      case 'refunded':
        return 'Remboursé';
      case 'failed':
        return 'Échoué';
      case 'trash':
        return 'Corbeille';
      case 'confirmed':
        return 'Confirmé';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    final label = _statusLabel(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        // Rectangle shape → no rounded corners
        borderRadius: BorderRadius.circular(4), // use 0 for sharp corners
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
