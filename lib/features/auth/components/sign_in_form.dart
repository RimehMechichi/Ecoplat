import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../../../services/email_service.dart';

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
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final rememberMe = await AuthLocalStorage.getRememberMe();
    if (rememberMe) {
      final credentials = await AuthLocalStorage.getSavedCredentials();
      setState(() {
        _rememberMe = true;
        _emailController.text = credentials['email'] ?? '';
        _passwordController.text = credentials['password'] ?? '';
      });
    }
  }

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
            decoration: InputDecoration(hintText: AppStrings.email),
          ),
          const SizedBox(height: AppDimensions.paddingL),

          TextFormField(
            controller: _passwordController,
            obscureText: _obscureText,
            onSaved: (value) {},
            decoration: InputDecoration(
              hintText: AppStrings.password,
              suffixIcon: GestureDetector(
                onTap: () => setState(() => _obscureText = !_obscureText),
                child: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingS),

          // ── Remember me + Forgot password row ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    activeColor: AppColors.primary,
                    onChanged: (value) {
                      setState(() => _rememberMe = value ?? false);
                    },
                  ),
                  Text(
                    'Se souvenir de moi',
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: _showForgotPasswordDialog,
                child: Text(
                  AppStrings.forgotPassword,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.paddingL),

          ElevatedButton(
            onPressed: state.isLoading
                ? null
                : () async {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();

                      final email = _emailController.text.trim();
                      final password = _passwordController.text.trim();

                      // Save or clear credentials based on checkbox
                      if (_rememberMe) {
                        await AuthLocalStorage.saveRememberMe(true);
                        await AuthLocalStorage.saveCredentials(email, password);
                      } else {
                        await AuthLocalStorage.clearCredentials();
                      }

                      controller.signIn(email, password);
                    }
                  },
            child: state.isLoading
                ? const CircularProgressIndicator(color: AppColors.surface)
                : Text(AppStrings.signIn),
          ),
        ],
      ),
    );
  }

  Future<void> _showForgotPasswordDialog() async {
    var resetEmail = _emailController.text.trim();

    await showDialog<void>(
      context: context,
      builder: (_) {
        var isSending = false;
        String? errorText;

        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> sendResetEmail() async {
              final email = resetEmail.trim();
              final validationError = AppValidators.validateEmail(email);
              if (validationError != null) {
                setDialogState(() => errorText = validationError);
                return;
              }

              setDialogState(() {
                isSending = true;
                errorText = null;
              });

              try {
                final result = await EmailService.sendForgotPasswordEmail(
                  toEmail: email,
                  userName: email.split('@').first,
                );

                if (!mounted || !dialogContext.mounted) return;
                if (!result.sent) {
                  setDialogState(() {
                    isSending = false;
                    errorText = result.message;
                  });
                  return;
                }

                Navigator.of(dialogContext).pop();
                SnackbarService.showSuccess(context, result.message);
              } catch (e) {
                if (!dialogContext.mounted) return;
                setDialogState(() {
                  isSending = false;
                  errorText =
                      'Impossible d\'envoyer l\'email. Verifiez votre adresse et reessayez.';
                });
              }
            }

            return AlertDialog(
              title: const Text('Reinitialiser le mot de passe'),
              content: TextFormField(
                initialValue: resetEmail,
                keyboardType: TextInputType.emailAddress,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: AppStrings.email,
                  errorText: errorText,
                ),
                onChanged: (value) {
                  resetEmail = value;
                },
                onFieldSubmitted: (_) {
                  if (!isSending) {
                    sendResetEmail();
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: isSending
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: isSending ? null : sendResetEmail,
                  child: isSending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Envoyer'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
