import 'package:ecoplat/features/store_features/orders/models/order_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/core.dart';
import '../../../services/payment_service.dart';
import '../../Welcome_main/client_nav_bar.dart';
import '../orders/models/order.dart';

class BookingFormScreen extends ConsumerStatefulWidget {
  const BookingFormScreen({super.key});

  @override
  ConsumerState<BookingFormScreen> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends ConsumerState<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _useSavedInfo = false;
  bool _isOnlinePayment = false;
  bool _isSubmitting = false;

  final _nameController = TextEditingController();
  final _prenomController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitOrder() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(signInControllerProvider).authResponse;
    if (_isOnlinePayment && (user == null || user.token.isEmpty)) {
      _showSnackBar(
        'Veuillez vous connecter pour payer en ligne.',
        Colors.orange,
      );
      return;
    }

    final cartItems = ref.read(cartControllerProvider).items;
    if (cartItems.isEmpty) {
      _showSnackBar('Votre panier est vide.', Colors.orange);
      return;
    }

    final order = OrderEntity(
      customerId: user?.userId ?? 0,
      firstName: _nameController.text.trim(),
      lastName: _prenomController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      note: _notesController.text.trim(),
      products: ref.read(cartControllerProvider).items,
      paymentMethod: _isOnlinePayment ? 'konnect' : 'cod',
      paymentMethodTitle: _isOnlinePayment
          ? 'Paiement Konnect'
          : 'Paiement a la livraison',
    );

    var keepSubmitting = false;
    setState(() => _isSubmitting = true);

    try {
      if (_isOnlinePayment) {
        keepSubmitting = await _processOnlinePayment(order);
      } else {
        await ref.read(ordersControllerProvider.notifier).addOrder(order);
        ref.read(cartControllerProvider.notifier).clearCart();
        keepSubmitting = true;
        _showSuccessAndNavigate();
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Erreur lors de la commande : $e', Colors.red);
    } finally {
      if (mounted && !keepSubmitting) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<bool> _processOnlinePayment(OrderEntity order) async {
    final user = ref.read(signInControllerProvider).authResponse;
    if (user == null || user.token.isEmpty) {
      throw Exception('Session utilisateur introuvable.');
    }

    final createdOrder = await ref
        .read(ordersControllerProvider.notifier)
        .addOrder(order, sendNotifications: false);

    try {
      final session = await ref
          .read(paymentServiceProvider)
          .createKonnectPayment(token: user.token, orderId: createdOrder.id);

      final opened = await launchUrl(
        session.payUrl,
        mode: LaunchMode.externalApplication,
      );

      if (!opened) {
        throw const PaymentException(
          "Impossible d'ouvrir la page de paiement.",
        );
      }

      if (!mounted) return false;
      final isPaid = await _showPaymentVerificationDialog(
        orderId: createdOrder.id,
      );

      if (!mounted) return false;
      if (isPaid) {
        await ref
            .read(ordersControllerProvider.notifier)
            .notifyOrderCreated(
              order: order,
              createdOrder: createdOrder,
              status: 'processing',
              statusLabel: 'paiement confirme',
            );
        ref.read(cartControllerProvider.notifier).clearCart();
        _showSuccessAndNavigate();
        return true;
      } else {
        _showSnackBar(
          "Commande en attente. Le paiement n'est pas encore confirme.",
          Colors.orange,
        );
        return false;
      }
    } catch (e) {
      final cancelled = await _cancelCreatedOnlineOrder(createdOrder);
      final cancelMessage = cancelled
          ? 'La commande temporaire #${createdOrder.id} a ete annulee.'
          : "La commande temporaire #${createdOrder.id} n'a pas pu etre annulee automatiquement.";
      throw PaymentException('${_plainErrorMessage(e)} $cancelMessage');
    }
  }

  Future<bool> _cancelCreatedOnlineOrder(OrderModel createdOrder) async {
    try {
      await ref
          .read(ordersControllerProvider.notifier)
          .cancelOrder(createdOrder.id);
      return true;
    } catch (e) {
      debugPrint('Unable to cancel unpaid order #${createdOrder.id}: $e');
      return false;
    }
  }

  String _plainErrorMessage(Object error) {
    final message = error.toString();
    const exceptionPrefix = 'Exception: ';
    return message.startsWith(exceptionPrefix)
        ? message.substring(exceptionPrefix.length)
        : message;
  }

  bool _isPaidOrderStatus(String status) {
    final normalized = status.toLowerCase().replaceFirst('wc-', '');
    return normalized == 'processing' || normalized == 'completed';
  }

  Future<bool> _showPaymentVerificationDialog({required int orderId}) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        var checking = false;
        String? message;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> verifyPayment() async {
              setDialogState(() {
                checking = true;
                message = null;
              });

              try {
                final order = await ref
                    .read(ordersControllerProvider.notifier)
                    .getOrderById(orderId);

                if (!context.mounted) return;
                if (_isPaidOrderStatus(order.status)) {
                  Navigator.of(dialogContext).pop(true);
                  return;
                }

                setDialogState(() {
                  checking = false;
                  message =
                      'Paiement pas encore confirme. Statut commande: ${order.status}.';
                });
              } catch (e) {
                if (!context.mounted) return;
                setDialogState(() {
                  checking = false;
                  message = e.toString();
                });
              }
            }

            return AlertDialog(
              title: const Text('Verification du paiement'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Apres le paiement Konnect, revenez ici et verifiez le statut.',
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      message!,
                      style: const TextStyle(color: Colors.orange),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: checking
                      ? null
                      : () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Plus tard'),
                ),
                ElevatedButton(
                  onPressed: checking ? null : verifyPayment,
                  child: checking
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Verifier'),
                ),
              ],
            );
          },
        );
      },
    );

    return result ?? false;
  }

  void _showSuccessAndNavigate() {
    if (!mounted) return;

    _showSnackBar('Commande passee avec succes !', AppColors.success);

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      ref.read(navIndexProvider.notifier).state = 0;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    });
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(ordersControllerProvider);
    final cartState = ref.watch(cartControllerProvider);
    final user = ref.read(signInControllerProvider).authResponse;
    final totalAmount = cartState.totalAmount;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Reserver votre commande',
          style: TextStyle(fontSize: 16),
        ),
        centerTitle: true,
      ),
      resizeToAvoidBottomInset: true,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pour finaliser votre reservation, veuillez completer les champs obligatoires.',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 20),
                CheckboxListTile(
                  title: const Text('Utiliser mes informations enregistrees'),
                  value: _useSavedInfo,
                  onChanged: (val) {
                    setState(() {
                      _useSavedInfo = val ?? false;
                      if (_useSavedInfo && user != null) {
                        _nameController.text = user.userDisplayName;
                        _emailController.text = user.userEmail;
                        _prenomController.text = user.userNicename;
                      }
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nom *',
                          hintText: 'nom',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Veuillez entrer votre nom'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _prenomController,
                        decoration: const InputDecoration(
                          labelText: 'Prenom *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Veuillez entrer votre prenom'
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Veuillez entrer votre email';
                    }
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim())) {
                      return 'Veuillez entrer un email valide';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Telephone *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Veuillez entrer votre numero de telephone'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes de commande (facultatif)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                const Divider(thickness: 2),
                const SizedBox(height: 16),
                Text(
                  'Mode de paiement',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                _buildPaymentMethodSelector(),
                const Divider(thickness: 2),
                const SizedBox(height: 16),
                _buildTotalSection(totalAmount),
                const SizedBox(height: 24),
                _buildSubmitButton(ordersState, totalAmount),
                if (ordersState.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      ordersState.error!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodSelector() {
    return Column(
      children: [
        _buildPaymentOption(
          selected: !_isOnlinePayment,
          title: 'Paiement a la livraison',
          subtitle: 'Payer a la reception de votre commande',
          icon: Icons.payments_outlined,
          onTap: () => setState(() => _isOnlinePayment = false),
        ),
        _buildPaymentOption(
          selected: _isOnlinePayment,
          title: 'Paiement en ligne',
          subtitle: 'Paiement securise via Konnect',
          icon: Icons.credit_card_outlined,
          onTap: () => setState(() => _isOnlinePayment = true),
        ),
      ],
    );
  }

  Widget _buildPaymentOption({
    required bool selected,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: AppColors.primary,
            ),
            const SizedBox(width: 12),
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalSection(double totalAmount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Total a payer:',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          '${totalAmount.toStringAsFixed(2)} DT',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(dynamic ordersState, double totalAmount) {
    final isLoading = _isSubmitting || (ordersState.loading as bool);
    final buttonText = isLoading
        ? 'Traitement...'
        : _isOnlinePayment
        ? 'Payer ${totalAmount.toStringAsFixed(2)} DT'
        : 'Confirmer la commande';

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isLoading ? null : _submitOrder,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey[300],
        ),
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(buttonText),
      ),
    );
  }
}
