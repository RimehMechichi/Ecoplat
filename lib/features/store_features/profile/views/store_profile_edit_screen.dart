import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ecoplat/core/core.dart';
import 'package:ecoplat/features/customer_features/stores/models/store.dart';
import 'package:ecoplat/features/store_features/tab_navigator.dart';

class StoreProfileEditScreen extends ConsumerStatefulWidget {
  const StoreProfileEditScreen({super.key});

  @override
  ConsumerState<StoreProfileEditScreen> createState() =>
      _StoreProfileEditScreenState();
}

class _StoreProfileEditScreenState
    extends ConsumerState<StoreProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;

  late TextEditingController _street1Controller;
  late TextEditingController _street2Controller;
  late TextEditingController _cityController;
  late TextEditingController _zipController;
  late TextEditingController _stateController;
  late TextEditingController _countryController;

  bool _isInit = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _street1Controller = TextEditingController();
    _street2Controller = TextEditingController();
    _cityController = TextEditingController();
    _zipController = TextEditingController();
    _stateController = TextEditingController();
    _countryController = TextEditingController(text: "TN");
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
    final authState = ref.read(signInControllerProvider);
    logger.d(
      "Auth response id has store ${authState.authResponse?.userId} ${authState.authResponse?.hasStore}",
    );
    final authResponse = authState.authResponse;

    if (authResponse != null) {
      await ref
          .read(storeProfileControllerProvider.notifier)
          .loadStore(authResponse.userId);

      final store = ref.read(storeProfileControllerProvider).store;
      if (store != null && mounted) {
        _nameController.text = store.storeName;
        _phoneController.text = store.phone;
        _street1Controller.text = store.address.street1;
        _street2Controller.text = store.address.street2;
        _cityController.text = store.address.city;
        _zipController.text = store.address.zip;
        _stateController.text = store.address.state;
        _countryController.text = store.address.country;
        setState(() {});
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _street1Controller.dispose();
    _street2Controller.dispose();
    _cityController.dispose();
    _zipController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _updateImage(bool isLogo) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final authState = ref.read(signInControllerProvider);
    final authResponse = authState.authResponse;
    if (authResponse == null) return;

    await ref
        .read(storeProfileControllerProvider.notifier)
        .uploadAndUpdateStoreImage(
          token: authResponse.token,
          storeId: authResponse.userId,
          imageFile: File(image.path),
          isLogo: isLogo,
        );

    if (mounted) {
      _loadData();
    }
  }

  void _onSavePressed() {
    if (!_formKey.currentState!.validate()) return;
    _saveProfile();
  }

  Future<void> _saveProfile() async {
    final authState = ref.read(signInControllerProvider);
    final authResponse = authState.authResponse;
    if (authResponse == null) return;

    final address = StoreAddress(
      street1: _street1Controller.text.trim(),
      street2: _street2Controller.text.trim(),
      city: _cityController.text.trim(),
      zip: _zipController.text.trim(),
      country: _countryController.text.trim(),
      state: _stateController.text.trim(),
    );

    await ref
        .read(storeProfileControllerProvider.notifier)
        .updateStoreInfo(
          token: authResponse.token,
          storeId: authResponse.userId,
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          address: address,
        );

    if (mounted) {
      final state = ref.read(storeProfileControllerProvider);
      if (state.error != null) {
        SnackbarService.showError(context, state.error!);
      } else {
        SnackbarService.showSuccess(context, AppStrings.storeProfileUpdated);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const TabNavigatorStore()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final storeState = ref.watch(storeProfileControllerProvider);
    final store = storeState.store;
    final isLoading = storeState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.editStoreProfile,
          style: AppTextStyles.headline5,
        ),
        centerTitle: true,
        actions: [
          if (isLoading)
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
              onPressed: _onSavePressed,
            ),
        ],
      ),
      body: isLoading && store == null
          ? const LoadingWidget(message: AppStrings.loadingStoreProfile)
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.paddingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Banner & Logo
                    SizedBox(
                      height: 200,
                      child: Stack(
                        children: [
                          // Banner
                          GestureDetector(
                            onTap: () => _updateImage(false),
                            child: Container(
                              width: double.infinity,
                              height: 150,
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                image: store?.banner != null &&
                                        store!.banner.isNotEmpty
                                    ? DecorationImage(
                                        image: NetworkImage(store.banner),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusL,
                                ),
                              ),
                              child: store?.banner == null ||
                                      store!.banner.isEmpty
                                  ? Center(
                                      child: Icon(
                                        Icons.add_a_photo,
                                        color: AppColors.textHint,
                                        size: AppDimensions.iconXL,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          // Edit Banner Icon
                          Positioned(
                            right: 8,
                            top: 8,
                            child: CircleAvatar(
                              backgroundColor: AppColors.surface,
                              radius: 16,
                              child: IconButton(
                                icon: Icon(
                                  Icons.edit,
                                  size: AppDimensions.iconS,
                                  color: AppColors.textPrimary,
                                ),
                                onPressed: () => _updateImage(false),
                                padding: EdgeInsets.zero,
                              ),
                            ),
                          ),

                          // Logo
                          Positioned(
                            left: 20,
                            bottom: 0,
                            child: GestureDetector(
                              onTap: () => _updateImage(true),
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.surface,
                                    width: 2,
                                  ),
                                  image: store?.gravatar != null &&
                                          store!.gravatar.isNotEmpty
                                      ? DecorationImage(
                                          image: NetworkImage(store.gravatar),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: store?.gravatar == null ||
                                        store!.gravatar.isEmpty
                                    ? Center(
                                        child: Icon(
                                          Icons.person,
                                          color: AppColors.textHint,
                                          size: AppDimensions.iconXL,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                          // Edit Logo Icon
                          Positioned(
                            left: 70,
                            bottom: 0,
                            child: CircleAvatar(
                              backgroundColor: AppColors.primary,
                              radius: 12,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: Icon(
                                  Icons.edit,
                                  size: 14,
                                  color: Colors.white,
                                ),
                                onPressed: () => _updateImage(true),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimensions.paddingXL),

                    Text(
                      AppStrings.generalInfo,
                      style: AppTextStyles.headline6,
                    ),
                    const SizedBox(height: AppDimensions.paddingL),

                    CustomTextField(
                      controller: _nameController,
                      label: AppStrings.storeNameLabel,
                      hint: AppStrings.storeNameHint,
                      validator: (v) =>
                          v == null || v.isEmpty ? AppStrings.fieldRequired : null,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    CustomTextField(
                      controller: _phoneController,
                      label: AppStrings.storePhoneLabel,
                      hint: AppStrings.storePhoneHint,
                      keyboardType: TextInputType.phone,
                    ),

                    const SizedBox(height: AppDimensions.paddingXL),

                    Text(
                      AppStrings.address,
                      style: AppTextStyles.headline6,
                    ),
                    const SizedBox(height: AppDimensions.paddingL),

                    CustomTextField(
                      controller: _street1Controller,
                      label: AppStrings.addressLine1,
                      hint: AppStrings.addressLine1Hint,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    CustomTextField(
                      controller: _street2Controller,
                      label: AppStrings.addressLine2,
                      hint: AppStrings.addressLine2Hint,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _cityController,
                            label: AppStrings.city,
                            hint: AppStrings.cityHint,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.paddingL),
                        Expanded(
                          child: CustomTextField(
                            controller: _zipController,
                            label: AppStrings.postalCode,
                            hint: AppStrings.postalCodeHint,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    CustomTextField(
                      controller: _stateController,
                      label: AppStrings.stateRegion,
                      hint: AppStrings.stateRegionHint,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    CustomTextField(
                      controller: _countryController,
                      label: AppStrings.country,
                      hint: AppStrings.countryHint,
                      enabled: false,
                    ),
                    const SizedBox(height: AppDimensions.paddingXL),

                    CustomButton(
                      text: AppStrings.saveChanges,
                      onPressed: _onSavePressed,
                      isLoading: isLoading,
                      icon: Icons.save,
                    ),
                    const SizedBox(height: AppDimensions.paddingL),
                  ],
                ),
              ),
            ),
    );
  }
}