import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';
import 'package:ecoplat/features/customer_features/stores/models/store.dart';
import 'package:ecoplat/features/store_features/tab_navigator.dart';
import '../components/form_adress_store.dart';
import '../components/upload_store_file.dart';

class CompleteStoreProfile extends ConsumerStatefulWidget {
  final VoidCallback? onCompleted;
  const CompleteStoreProfile({super.key, this.onCompleted});

  @override
  ConsumerState<CompleteStoreProfile> createState() =>
      _CompleteStoreProfileState();
}

class _CompleteStoreProfileState extends ConsumerState<CompleteStoreProfile> {
  int _currentStep = 0;
  StoreAddress? _storeAddress;
  File? _pickedImage;
  bool _isLoading = false;

  Future<void> _continue() async {
    final stateAuth = ref.read(signInControllerProvider);
    final controller = ref.read(storeProfileControllerProvider.notifier);
    final storeProfileState = ref.read(storeProfileControllerProvider);

    setState(() => _isLoading = true);

    try {
      if (_currentStep == 0) {
        // Validate address before proceeding
        if (_storeAddress == null) {
          ref
              .read(storeProfileControllerProvider.notifier)
              .setError(AppStrings.errorPleaseFillAddress);
          return;
        }

        await controller.updateStoreAddress(
          stateAuth.authResponse!.token,
          stateAuth.authResponse!.userId,
          _storeAddress!,
        );

        // Only proceed if update was successful
        if (storeProfileState.error == null) {
          setState(() => _currentStep = 1);
        }
      } else if (_currentStep == 1) {
        // Validate image before uploading
        if (_pickedImage == null) {
          ref
              .read(storeProfileControllerProvider.notifier)
              .setError(AppStrings.errorPleaseSelectImage);
          return;
        }

        await controller.uploadAndUpdateStoreImage(
          token: stateAuth.authResponse?.token ?? "",
          storeId: stateAuth.authResponse?.userId ?? 0,
          imageFile: _pickedImage!,
          isLogo: true,
        );

        if (storeProfileState.error == null &&
            storeProfileState.successMessage != null) {
          ref.read(profileCompletedProvider.notifier).state = true;
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const TabNavigatorStore()),
            );
          }
        }
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _cancel() {
    if (_currentStep > 0 && !_isLoading) {
      setState(() => _currentStep -= 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(storeProfileControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.completeProfile,
          style: AppTextStyles.headline4,
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stepper(
                type: StepperType.horizontal,
                currentStep: _currentStep,
                onStepContinue: _continue,
                onStepCancel: _cancel,
                controlsBuilder: (context, details) {
                  return Row(
                    children: [
                      if (_currentStep > 0)
                        Expanded(
                          child: CustomButton(
                            text: AppStrings.previousStep,
                            onPressed: _cancel,
                            isOutlined: true,
                          ),
                        ),
                      if (_currentStep > 0) const SizedBox(width: AppDimensions.paddingS),
                      Expanded(
                        child: CustomButton(
                          text: _currentStep == 1 ? AppStrings.finish : AppStrings.continueText,
                          onPressed: _continue,
                          isLoading: _isLoading,
                        ),
                      ),
                    ],
                  );
                },
                steps: [
                  /// ---------------- STEP 1 ----------------
                  Step(
                    title: Text(AppStrings.generalInfo),
                    isActive: _currentStep >= 0,
                    state: _currentStep > 0
                        ? StepState.complete
                        : StepState.indexed,
                    content: FormAdressStore(
                      onChanged: (value) => _storeAddress = value,
                    ),
                  ),

                  /// ---------------- STEP 2 ----------------
                  Step(
                    title: Text(AppStrings.address),
                    isActive: _currentStep >= 1,
                    state: _currentStep > 1
                        ? StepState.complete
                        : StepState.indexed,
                    content: StoreLogoUploader(
                      onChanged: (file) {
                        setState(() => _pickedImage = file);
                      },
                    ),
                  ),
                ],
              ),
            ),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingM),
                child: Text(
                  state.error ?? "",
                  style: AppTextStyles.errorMessage,
                ),
              ),
            if (state.successMessage != null)
              Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingM),
                child: Text(
                  state.successMessage ?? "",
                  style: AppTextStyles.successMessage,
                ),
              ),
          ],
        ),
      ),
    );
  }
}