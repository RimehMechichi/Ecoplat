// lib/features/customer_features/booking/booking_screen.dart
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
  final _firstNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _firstNameController.dispose();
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
        AppStrings.pleaseLoginForOnlinePayment,
        AppColors.warning,
      );
      return;
    }

    final cartItems = ref.read(cartControllerProvider).items;
    if (cartItems.isEmpty) {
      _showSnackBar(AppStrings.cartEmpty, AppColors.warning);
      return;
    }

    final order = OrderEntity(
      customerId: user?.userId ?? 0,
      firstName: _firstNameController.text.trim(),
      lastName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      note: _notesController.text.trim(),
      products: ref.read(cartControllerProvider).items,
      paymentMethod: _isOnlinePayment ? 'konnect' : 'cod',
      paymentMethodTitle: _isOnlinePayment
          ? AppStrings.onlinePayment
          : AppStrings.cashOnDelivery,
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
      _showSnackBar(
        '${AppStrings.errorCreatingOrder}: ${_plainErrorMessage(e)}',
        AppColors.error,
      );
    } finally {
      if (mounted && !keepSubmitting) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<bool> _processOnlinePayment(OrderEntity order) async {
    final user = ref.read(signInControllerProvider).authResponse;
    if (user == null || user.token.isEmpty) {
      throw Exception(AppStrings.sessionExpired);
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
              statusLabel: AppStrings.statusProcessing,
            );
        ref.read(cartControllerProvider.notifier).clearCart();
        _showSuccessAndNavigate();
        return true;
      } else {
        _showSnackBar(
          AppStrings.paymentPendingMessage,
          AppColors.warning,
        );
        return false;
      }
    } catch (e) {
      final cancelled = await _cancelCreatedOnlineOrder(createdOrder);
      final cancelMessage = cancelled
          ? AppStrings.orderCancelled
          : AppStrings.orderNotCancelled;
      throw PaymentException(
        '${_plainErrorMessage(e)} ${AppStrings.paymentFailedDetails} $cancelMessage',
      );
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
                      '${AppStrings.paymentNotConfirmed} ${AppStrings.status}: ${order.status}.';
                });
              } catch (e) {
                if (!context.mounted) return;
                setDialogState(() {
                  checking = false;
                  message = _plainErrorMessage(e);
                });
              }
            }

            return AlertDialog(
              title: Text(AppStrings.verifyPayment),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.paymentVerificationMessage),
                  if (message != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      message!,
                      style: TextStyle(color: AppColors.warning),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: checking
                      ? null
                      : () => Navigator.of(dialogContext).pop(false),
                  child: Text(AppStrings.later),
                ),
                ElevatedButton(
                  onPressed: checking ? null : verifyPayment,
                  child: checking
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(AppStrings.verify),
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

    _showSnackBar(AppStrings.orderPlaced, AppColors.success);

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
    ).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(ordersControllerProvider);
    final cartState = ref.watch(cartControllerProvider);
    final user = ref.read(signInControllerProvider).authResponse;
    final totalAmount = cartState.totalAmount;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.reserveYourOrder,
          style: AppTextStyles.headline6,
        ),
        centerTitle: true,
      ),
      resizeToAvoidBottomInset: true,
      body: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.bookingInstructions,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingL),
                CheckboxListTile(
                  title: Text(AppStrings.useSavedInfo),
                  value: _useSavedInfo,
                  onChanged: (val) {
                    setState(() {
                      _useSavedInfo = val ?? false;
                      if (_useSavedInfo && user != null) {
                        _nameController.text = user.userDisplayName;
                        _emailController.text = user.userEmail;
                        _firstNameController.text = user.userNicename;
                      }
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                const SizedBox(height: AppDimensions.paddingL),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: '${AppStrings.lastName} *',
                          hintText: AppStrings.enterLastName,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? AppStrings.lastNameRequired
                            : null,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.paddingS),
                    Expanded(
                      child: TextFormField(
                        controller: _firstNameController,
                        decoration: InputDecoration(
                          labelText: '${AppStrings.firstName} *',
                          hintText: AppStrings.enterFirstName,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? AppStrings.firstNameRequired
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.paddingL),
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: '${AppStrings.email} *',
                    hintText: AppStrings.enterEmail,
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return AppStrings.emailRequired;
                    }
                    if (!RegExp(AppConstants.emailRegex).hasMatch(v.trim())) {
                      return AppStrings.invalidEmail;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDimensions.paddingL),
                TextFormField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: '${AppStrings.phoneNumber} *',
                    hintText: AppStrings.enterPhoneNumber,
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? AppStrings.phoneRequired
                      : null,
                ),
                const SizedBox(height: AppDimensions.paddingL),
                TextFormField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: AppStrings.orderNotesOptional,
                    hintText: AppStrings.orderNotesHint,
                    border: const OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: AppDimensions.paddingXL),
                const Divider(thickness: 2),
                const SizedBox(height: AppDimensions.paddingL),
                Text(
                  AppStrings.paymentMethodTitle,
                  style: AppTextStyles.headline6.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingM),
                _buildPaymentMethodSelector(),
                const Divider(thickness: 2),
                const SizedBox(height: AppDimensions.paddingL),
                _buildTotalSection(totalAmount),
                const SizedBox(height: AppDimensions.paddingXL),
                _buildSubmitButton(ordersState, totalAmount),
                if (ordersState.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppDimensions.paddingL),
                    child: Text(
                      ordersState.error!,
                      style: TextStyle(color: AppColors.error),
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
          title: AppStrings.cashOnDelivery,
          subtitle: AppStrings.cashOnDeliverySubtitle,
          icon: Icons.payments_outlined,
          onTap: () => setState(() => _isOnlinePayment = false),
        ),
        _buildPaymentOption(
          selected: _isOnlinePayment,
          title: AppStrings.onlinePayment,
          subtitle: AppStrings.onlinePaymentSubtitle,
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
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingS),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppDimensions.paddingM),
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: AppDimensions.paddingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bodyMedium),
                  const SizedBox(height: AppDimensions.paddingXS),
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
        Text(
          AppStrings.totalToPay,
          style: AppTextStyles.headline6,
        ),
        Text(
          '${totalAmount.toStringAsFixed(2)} ${AppStrings.currency}',
          style: AppTextStyles.headline5.copyWith(
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(dynamic ordersState, double totalAmount) {
    final isLoading = _isSubmitting || (ordersState.loading as bool);
    final buttonText = isLoading
        ? AppStrings.processing
        : _isOnlinePayment
        ? '${AppStrings.pay} ${totalAmount.toStringAsFixed(2)} ${AppStrings.currency}'
        : AppStrings.confirmOrder;

    return SizedBox(
      width: double.infinity,
      height: AppDimensions.buttonHeight,
      child: ElevatedButton(
        onPressed: isLoading ? null : _submitOrder,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey[300],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          ),
        ),
        child: isLoading
            ? const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              )
            : Text(
                buttonText,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}