import 'dart:io';

import 'package:ecoplat/core/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/components/form_address_store.dart';
import '../../../auth/components/upload_store_file.dart';
import '../../../customer_features/stores/models/store_address.dart';
import '../../tab_navigator.dart';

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

  Future<void> _continue() async {
    final authState    = ref.read(signInControllerProvider);
    final controller   = ref.read(storeProfileControllerProvider.notifier);
    final authResponse = authState.authResponse;

    if (authResponse == null) return;

    if (_currentStep == 0) {
      if (_storeAddress == null) {
        controller.setError('Veuillez remplir les informations d\'adresse.');
        return;
      }

      await controller.updateStoreAddress(
        authResponse.token,
        authResponse.userId,
        _storeAddress!,
      );

      // Re-read AFTER the await — stale snapshot would always show no error
      final result = ref.read(storeProfileControllerProvider);
      if (result.error == null && mounted) {
        setState(() => _currentStep = 1);
      }
    } else if (_currentStep == 1) {
      if (_pickedImage == null) {
        controller.setError('Veuillez sélectionner une image.');
        return;
      }

      await controller.uploadAndUpdateStoreImage(
        token:     authResponse.token,
        storeId:   authResponse.userId,
        imageFile: _pickedImage!,
        isLogo:    true,
      );

      final result = ref.read(storeProfileControllerProvider);
      if (result.error == null && mounted) {
        ref.read(profileCompletedProvider.notifier).state = true;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const TabNavigatorStore()),
        );
      }
    }
  }

  void _cancel() {
    if (_currentStep > 0) {
      ref.read(storeProfileControllerProvider.notifier).clearError();
      setState(() => _currentStep -= 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state     = ref.watch(storeProfileControllerProvider);
    final isLoading = state.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Completer le profil', style: TextStyle(fontSize: 22)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stepper(
                type: StepperType.horizontal,
                currentStep: _currentStep,
                onStepContinue: isLoading ? null : _continue,
                onStepCancel:   isLoading ? null : _cancel,
                steps: [
                  Step(
                    title: const Text('Adresse'),
                    isActive: _currentStep >= 0,
                    state: _currentStep > 0
                        ? StepState.complete
                        : StepState.indexed,
                    content: FormAddressStore(          // ← fixed name
                      onChanged: (value) => _storeAddress = value,
                    ),
                  ),
                  Step(
                    title: const Text('Logo'),
                    isActive: _currentStep >= 1,
                    state: _currentStep > 1
                        ? StepState.complete
                        : StepState.indexed,
                    content: StoreLogoUploader(
                      onChanged: (file) => setState(() => _pickedImage = file),
                    ),
                  ),
                ],
              ),
            ),

            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: CircularProgressIndicator(),
              ),

            if (state.error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  state.error!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),

            if (state.successMessage != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  state.successMessage!,
                  style: const TextStyle(color: Colors.green),
                  textAlign: TextAlign.center,
                ),
              ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}