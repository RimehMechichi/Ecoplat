import 'package:ecoplat/features/auth/views/sign_in_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/validators.dart';
import '../models/signup_form_vendor.dart';

class FormInfoStore extends ConsumerStatefulWidget {
  const FormInfoStore({super.key});

  @override
  ConsumerState<FormInfoStore> createState() => _FormInfoStoreState();
}

class _FormInfoStoreState extends ConsumerState<FormInfoStore> {
  final _formKey = GlobalKey<FormState>();

  // ✅ Controllers initialized directly
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _storeNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscureText = true;
  late SignupVendorForm vendorForm;

  @override
  void initState() {
    super.initState();
    // Initialize vendorForm using the empty() helper method
    vendorForm = SignupVendorForm.empty();
  }

  @override
  void dispose() {
    // ✅ Always dispose controllers to free memory
    _firstNameController.dispose();
    _lastNameController.dispose();
    _storeNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(signUpControllerProvider);
    final controller = ref.read(signUpControllerProvider.notifier);

    if (state.registerResponse != null && state.registerResponse!.success) {
      Future.microtask(() {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const SignInScreen()),
        );
      });
    }

    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _storeNameController,
            validator: requiredValidator.call,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.text,
            decoration: const InputDecoration(hintText: "Nom du magasin"),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _lastNameController,
                  validator: requiredValidator.call,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(hintText: "Nom"),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _firstNameController,
                  validator: requiredValidator.call,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(hintText: "Prénom"),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailController,
            validator: emailValidator.call,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: "Adresse Email"),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _phoneController,
            validator: phoneNumberValidator.call,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: "Téléphone"),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _usernameController,
            validator: requiredValidator.call,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(hintText: "Nom d'utilisateur"),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscureText,
            textInputAction: TextInputAction.next,

            decoration: InputDecoration(
              hintText: "Mot de passe",
              suffixIcon: GestureDetector(
                onTap: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
                child: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: _obscureText,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Veuillez confirmer le mot de passe";
              }
              if (value != _passwordController.text) {
                return "Les mots de passe ne correspondent pas";
              }
              return null;
            },
            decoration: InputDecoration(
              hintText: "Confirmer le mot de passe",
              suffixIcon: GestureDetector(
                onTap: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
                child: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: state.isLoading
                ? null
                : () {
                    if (_formKey.currentState!.validate()) {
                      vendorForm.storeName = _storeNameController.text;
                      vendorForm.username = _usernameController.text;
                      vendorForm.firstName = _firstNameController.text;
                      vendorForm.lastName = _lastNameController.text;
                      vendorForm.email = _emailController.text;
                      vendorForm.password = _passwordController.text;
                      vendorForm.phone = _phoneController.text;

                      controller.signUpVendor(vendorForm);
                    }
                  },
            child: state.isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text("S'inscrire"),
          ),
          if (state.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                state.errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),

          // Affichage du succès
          if (state.registerResponse != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                state.registerResponse!.message,
                style: TextStyle(
                  color: state.registerResponse!.success
                      ? Colors.green
                      : Colors.red,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
