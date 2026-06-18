import 'package:ecoplat/features/Welcome_main/main_screen.dart';
import 'package:flutter/material.dart';

import '../../../core/nav_index_provider.dart';
import '../../../core/providers.dart';
import '../../../core/constants/constants.dart';
import '../../../core/utils/validators.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SignUpForm extends ConsumerStatefulWidget {
  const SignUpForm({super.key});

  @override
  ConsumerState<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends ConsumerState<SignUpForm> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(signUpControllerProvider);
    final controller = ref.read(signUpControllerProvider.notifier);

    if (state.registerResponse != null && state.registerResponse!.success) {
      Future.microtask(() {
        if (!mounted) return;
        ref.read(navIndexProvider.notifier).state = 4;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      });
    }

    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Nom + Prénom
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

          // Email
          TextFormField(
            controller: _emailController,
            validator: emailValidator.call,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: "Adresse Email"),
          ),
          const SizedBox(height: 16),

          // Username
          TextFormField(
            controller: _usernameController,
            validator: requiredValidator.call,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(hintText: "Nom d'utilisateur"),
          ),
          const SizedBox(height: 16),

          // Password
          TextFormField(
            controller: _passwordController,
            obscureText: _obscureText,
            //   validator: passwordValidator,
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
                  color: bodyTextColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Confirm Password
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
                  color: bodyTextColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Bouton Sign Up
          ElevatedButton(
            onPressed: state.isLoading
                ? null
                : () {
                    if (_formKey.currentState!.validate()) {
                      controller.signUp(
                        _emailController.text.trim(),
                        _passwordController.text.trim(),
                        _firstNameController.text.trim(),
                        _lastNameController.text.trim(),
                        _usernameController.text.trim(),
                      );
                    }
                  },
            child: state.isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text("S'inscrire"),
          ),

          // Affichage des erreurs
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
