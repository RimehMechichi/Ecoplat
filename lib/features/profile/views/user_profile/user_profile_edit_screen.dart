import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';
import 'package:ecoplat/features/Welcome_main/client_nav_bar.dart';

class UserProfileEditScreen extends ConsumerStatefulWidget {
  const UserProfileEditScreen({super.key});

  @override
  ConsumerState<UserProfileEditScreen> createState() =>
      _UserProfileEditScreenState();
}

class _UserProfileEditScreenState extends ConsumerState<UserProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;

  bool _isInit = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadData();
      });
      _isInit = false;
    }
  }

  Future<void> _loadData() async {
    if (_isLoading) return; 
    _isLoading = true;

    final authState = ref.read(signInControllerProvider);
    final authResponse = authState.authResponse;

    if (authResponse != null && authResponse.userId > 0) {
      await ref
          .read(userProfileControllerProvider.notifier)
          .loadUser(authResponse.userId, authResponse.token);

      final userState = ref.read(userProfileControllerProvider);
      final user = userState.user;
      
      if (user != null && mounted) {
        _firstNameController.text = user.firstName;
        _lastNameController.text = user.lastName;
        setState(() {});
      }
    }
    _isLoading = false;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final authState = ref.read(signInControllerProvider);
    final authResponse = authState.authResponse;
    if (authResponse == null) return;

    setState(() => _isLoading = true);

    try {
      await ref
          .read(userProfileControllerProvider.notifier)
          .updateUser(
            userId: authResponse.userId,
            token: authResponse.token,
            firstName: _firstNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
          );

      if (mounted) {
        final state = ref.read(userProfileControllerProvider);
        if (state.error != null) {
          SnackbarService.showError(context, state.error!);
        } else {
          SnackbarService.showSuccess(
            context,
            state.successMessage ?? AppStrings.profileUpdated,
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MainScreen()),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        SnackbarService.showError(
          context,
          'Erreur lors de la mise à jour: $e',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProfileControllerProvider);
    final user = userState.user;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.editProfile,
          style: AppTextStyles.headline5,
        ),
        centerTitle: true,
        actions: [
          if (userState.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(right: 16.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _saveProfile,
            ),
        ],
      ),
      body: userState.isLoading && user == null
          ? const LoadingWidget()
          : Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingL),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.personalInfo,
                      style: AppTextStyles.headline6,
                    ),
                    const SizedBox(height: AppDimensions.paddingL),
                    CustomTextField(
                      controller: _firstNameController,
                      label: AppStrings.firstName,
                      hint: AppStrings.enterFirstName,
                      validator: (value) =>
                          value == null || value.isEmpty
                              ? AppStrings.firstNameRequired
                              : null,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),
                    CustomTextField(
                      controller: _lastNameController,
                      label: AppStrings.lastName,
                      hint: AppStrings.enterLastName,
                      validator: (value) =>
                          value == null || value.isEmpty
                              ? AppStrings.lastNameRequired
                              : null,
                    ),
                    const SizedBox(height: AppDimensions.paddingL),
                    CustomButton(
                      text: AppStrings.save,
                      onPressed: _saveProfile,
                      isLoading: userState.isLoading,
                      icon: Icons.save,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}