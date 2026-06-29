import 'package:ecoplat/core/providers/providers.dart';
import 'package:ecoplat/features/store_features/orders/models/order_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/core.dart';
import '../../../core/nav_index_provider.dart';
import '../../Welcome_main/client_nav_bar.dart';
import '../../paiement/views/payment_methods_screen.dart';
import '../../paiement/models/payment_method_model.dart';
import '../../../core/providers/payment_methods_provider.dart';

class BookingFormScreen extends ConsumerStatefulWidget {
  const BookingFormScreen({super.key});

  @override
  ConsumerState<BookingFormScreen> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends ConsumerState<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _useSavedInfo = false;

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  // Payment method
  bool _isOnlinePayment = false;
  PaymentMethodModel? _selectedSavedPaymentMethod;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(paymentMethodsProvider);
    });
  }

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
    if (!_formKey.currentState!.validate()) return;

    if (_isOnlinePayment && _selectedSavedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez sélectionner ou ajouter une carte de paiement',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final user = ref.read(signInControllerProvider).authResponse;

    final order = OrderEntity(
      customerId: user?.userId ?? 0,
      firstName: _nameController.text,
      lastName: _prenomController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      note: _notesController.text,
      products: ref.read(cartControllerProvider).items,
    );

    try {
      if (_isOnlinePayment) {
        await _processOnlinePayment(order, _selectedSavedPaymentMethod!);
      } else {
        await ref.read(ordersControllerProvider.notifier).addOrder(order);
        ref.read(cartControllerProvider.notifier).clearCart();
        _showSuccessAndNavigate();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la commande : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _processOnlinePayment(
    OrderEntity order,
    PaymentMethodModel paymentMethod,
  ) async {
    // No PaymentWebView / gateway integration yet — treat saved card selection
    // as confirmation and place the order directly.
    await ref.read(ordersControllerProvider.notifier).addOrder(order);
    ref.read(cartControllerProvider.notifier).clearCart();
    _showSuccessAndNavigate();
  }

  void _showSuccessAndNavigate() {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Commande passée avec succès !'),
        duration: Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      ref.read(navIndexProvider.notifier).state = 0;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    });
  }

  // ─────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(ordersControllerProvider);
    final cartState = ref.watch(cartControllerProvider);
    final user = ref.read(signInControllerProvider).authResponse;
    final savedMethods = ref.watch(paymentMethodsProvider);
    final totalAmount = cartState.totalAmount;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Réserver votre commande',
          style: TextStyle(fontSize: 16),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.payment),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PaymentMethodsScreen()),
            ),
          ),
        ],
      ),
      resizeToAvoidBottomInset: true,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pour finaliser votre réservation, \nveuillez compléter l\'ensemble des champs obligatoires du formulaire.',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 20),

                // ── Use saved info ──────────────────────────────
                CheckboxListTile(
                  title: const Text('Utiliser mes informations enregistrées'),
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

                // ── Name / Last name ────────────────────────────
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
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Veuillez entrer votre nom'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _prenomController,
                        decoration: const InputDecoration(
                          labelText: 'Prénom *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Veuillez entrer votre prénom'
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ── Email ───────────────────────────────────────
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.isEmpty)
                      return 'Veuillez entrer votre email';
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) {
                      return 'Veuillez entrer un email valide';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ── Phone ───────────────────────────────────────
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Téléphone *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Veuillez entrer votre numéro de téléphone'
                      : null,
                ),
                const SizedBox(height: 16),

                // ── Notes ───────────────────────────────────────
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes de commande (facultatif)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),

                // ── Payment section ─────────────────────────────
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
                const SizedBox(height: 16),

                if (_isOnlinePayment)
                  _buildSavedPaymentMethodsSection(savedMethods),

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

  // ─────────────────────────────────────────────────────────────
  // WIDGETS
  // ─────────────────────────────────────────────────────────────

  Widget _buildPaymentMethodSelector() {
    return Column(
      children: [
        RadioListTile<bool>(
          title: const Text('Paiement à la livraison'),
          subtitle: const Text(
            'Payer à la réception de votre commande',
            style: TextStyle(fontSize: 12),
          ),
          value: false,
          groupValue: _isOnlinePayment,
          onChanged: (value) {
            setState(() {
              _isOnlinePayment = value ?? false;
              if (!_isOnlinePayment) _selectedSavedPaymentMethod = null;
            });
          },
          secondary: const Icon(
            Icons.payments_outlined,
            color: AppColors.primary,
          ),
          activeColor: AppColors.primary,
        ),
        RadioListTile<bool>(
          title: const Text('Paiement en ligne'),
          subtitle: const Text(
            'Paiement sécurisé par carte bancaire',
            style: TextStyle(fontSize: 12),
          ),
          value: true,
          groupValue: _isOnlinePayment,
          onChanged: (value) {
            setState(() {
              _isOnlinePayment = value ?? false;
            });
          },
          secondary: const Icon(
            Icons.credit_card_outlined,
            color: AppColors.primary,
          ),
          activeColor: AppColors.primary,
        ),
      ],
    );
  }

  Widget _buildSavedPaymentMethodsSection(
    List<PaymentMethodModel> savedMethods,
  ) {
    if (savedMethods.isEmpty) {
      return Card(
        color: AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const Text(
                'Aucune carte enregistrée',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PaymentMethodsScreen(),
                  ),
                ),
                icon: const Icon(Icons.add_card, color: AppColors.primary),
                label: const Text(
                  'Ajouter une carte',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choisir une carte sauvegardée',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        ...savedMethods.map(
          (method) => RadioListTile<PaymentMethodModel>(
            title: Text(method.maskedCardNumber),
            subtitle: Text('Expire: ${method.expiryDate}'),
            value: method,
            groupValue: _selectedSavedPaymentMethod,
            onChanged: (value) =>
                setState(() => _selectedSavedPaymentMethod = value),
            secondary: Icon(method.brandIcon, color: AppColors.primary),
            activeColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PaymentMethodsScreen()),
          ),
          icon: const Icon(Icons.settings, color: AppColors.primary),
          label: const Text(
            'Gérer mes moyens de paiement',
            style: TextStyle(color: AppColors.primary),
          ),
        ),
      ],
    );
  }

  Widget _buildTotalSection(double totalAmount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Total à payer:',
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
    final bool isLoading = ordersState.loading as bool;
    final bool hasCardSelected = _selectedSavedPaymentMethod != null;
    final bool canSubmit = !_isOnlinePayment || hasCardSelected;

    final String buttonText;
    if (isLoading) {
      buttonText = 'Traitement...';
    } else if (_isOnlinePayment) {
      buttonText = hasCardSelected
          ? 'Payer ${totalAmount.toStringAsFixed(2)} DT'
          : 'Sélectionner une carte';
    } else {
      buttonText = 'Confirmer la commande';
    }

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isLoading || !canSubmit ? null : _submitOrder,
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
