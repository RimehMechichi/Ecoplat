import 'package:flutter/material.dart';

import '../../../core/core.dart';

class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.paymentMethods, style: AppTextStyles.headline5),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        children: const [
          _PaymentMethodInfoCard(
            icon: Icons.payments_outlined,
            title: 'Paiement a la livraison',
            subtitle: 'Le client paie a la reception de la commande.',
          ),
          SizedBox(height: AppDimensions.paddingM),
          _PaymentMethodInfoCard(
            icon: Icons.credit_card_outlined,
            title: 'Paiement en ligne Konnect',
            subtitle:
                'Le paiement par carte est effectue sur la page securisee Konnect pendant la commande.',
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _PaymentMethodInfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        side: BorderSide(color: AppColors.border),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: AppColors.primary,
          size: AppDimensions.iconL,
        ),
        title: Text(title, style: AppTextStyles.bodyMedium),
        subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
      ),
    );
  }
}
