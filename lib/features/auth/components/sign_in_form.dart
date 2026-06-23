import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/core.dart';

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
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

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
            decoration: InputDecoration(
              hintText: AppStrings.email,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingL),

          TextFormField(
            controller: _passwordController,
            obscureText: _obscureText,
            onSaved: (value) {},
            decoration: InputDecoration(
              hintText: AppStrings.password,
              suffixIcon: GestureDetector(
                onTap: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
                child: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingL),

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
              AppStrings.forgotPassword,
              style: AppTextStyles.bodySmall.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(height: AppDimensions.paddingL),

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
                    }
                  },
            child: state.isLoading
                ? const CircularProgressIndicator(
                    color: AppColors.surface,
                  )
                : Text(AppStrings.signIn),
          ),
        ],
      ),
    );
  }
}