import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/providers.dart';
import '../../../core/constants/constants.dart';
import '../../../core/utils/validators.dart';

class SignInForm extends ConsumerStatefulWidget {
  const SignInForm({super.key});

  @override
  ConsumerState<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends ConsumerState<SignInForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(signInControllerProvider);
    final controller = ref.read(signInControllerProvider.notifier);

    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _emailController,
            validator: emailValidator.call,
            onSaved: (value) {},
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: "Address Email"),
          ),
          const SizedBox(height: defaultPadding),

          TextFormField(
            controller: _passwordController,
            obscureText: _obscureText,

            onSaved: (value) {},
            decoration: InputDecoration(
              hintText: "Mot de passe",
              suffixIcon: GestureDetector(
                onTap: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
                child: _obscureText
                    ? const Icon(Icons.visibility_off, color: bodyTextColor)
                    : const Icon(Icons.visibility, color: bodyTextColor),
              ),
            ),
          ),
          const SizedBox(height: defaultPadding),

          GestureDetector(
            onTap: () async {
              final uri = Uri.parse(
                "https://ecoplat.tn/mon-compte/lost-password/",
              );

              if (await canLaunchUrl(uri)) {
                await launchUrl(
                  uri,
                 
                  mode: LaunchMode.externalApplication,
                );
              } else {
                debugPrint("Impossible d'ouvrir l'URL");
              }
            },
            child: Text(
              "Oublier le mot de passe ?",
              style: Theme.of(
                context,
              ).textTheme.bodySmall!.copyWith(fontWeight: FontWeight.w500),
            ),
          ),

          const SizedBox(height: defaultPadding),

          ElevatedButton(
            onPressed: state.isLoading
                ? null
                : () {
                    if (_formKey.currentState!.validate()) {
                      controller.signIn(
                        _emailController.text.trim(),
                        _passwordController.text.trim(),
                      );
                      _formKey.currentState!.save();

                      /*
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FindRestaurantsScreen(),
                  ),
                      (_) => true,
                );
                */
                    }
                  },
            child: state.isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text("Se connecter"),
          ),

          /*  if (state.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                state.errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
            */
        ],
      ),
    );
  }
}
