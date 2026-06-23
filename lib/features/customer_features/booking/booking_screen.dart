import 'package:ecoplat/core/providers/providers.dart';
import 'package:ecoplat/features/store_features/orders/models/order_entity.dart';
import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/nav_index_provider.dart';
import '../../Welcome_main/main_screen.dart';

class BookingFormScreen extends ConsumerStatefulWidget {
  const BookingFormScreen({super.key});

  @override
  ConsumerState<BookingFormScreen> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends ConsumerState<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _useSavedInfo = false;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ordersControllerProvider);
    final cartState = ref.watch(cartControllerProvider);
    final cartController = ref.read(cartControllerProvider.notifier);
    final user = ref.read(signInControllerProvider).authResponse;
    void submit() async {
      final order = OrderEntity(
        firstName: _nameController.text,
        lastName: _prenomController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        note: _nameController.text,
        customerId: user?.userId ?? 0,
        products: cartState.items,
      );

      try {
        await ref.read(ordersControllerProvider.notifier).addOrder(order);
        cartController.clearCart();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Commande passée avec succès !"),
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
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Erreur lors de la commande : $e"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Réserver votre commande",
          style: TextStyle(fontSize: 16),
        ),
        centerTitle: true,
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
                  "Pour finaliser votre réservation, \nveuillez compléter l’ensemble des champs obligatoires du formulaire.",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 20),
                CheckboxListTile(
                  title: const Text("Utiliser mes informations enregistrées"),
                  value: _useSavedInfo,
                  onChanged: (val) {
                    setState(() {
                      _useSavedInfo = val ?? false;
                      _nameController.text = user!.userDisplayName;
                      _emailController.text = user.userEmail;
                      _prenomController.text = user.userNicename;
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
                          labelText: "Nom",
                          hintText: "nom",
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Veuillez entrer votre nom ";
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _prenomController,
                        decoration: const InputDecoration(labelText: "Prénom"),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Veuillez entrer votre prénom";
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Email
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: "Email"),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Veuillez entrer votre email";
                    }
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                      return "Veuillez entrer un email valide";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Téléphone
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: "Téléphone"),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Veuillez entrer votre numéro de téléphone";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: "Notes de commande (facultatif)",
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      submit();
                    }
                  },
                  child: state.loading
                      ? const CircularProgressIndicator()
                      : const Text("Commander"),
                ),

                if (state.error != null)
                  Text(state.error!, style: const TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
