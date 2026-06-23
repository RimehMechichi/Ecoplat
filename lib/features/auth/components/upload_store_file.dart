import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/core.dart';

class StoreLogoUploader extends ConsumerStatefulWidget {
  final ValueChanged<File> onChanged;
  final File? initialImage;

  const StoreLogoUploader({
    super.key,
    required this.onChanged,
    this.initialImage,
  });

  @override
  ConsumerState<StoreLogoUploader> createState() => _StoreLogoUploaderState();
}

class _StoreLogoUploaderState extends ConsumerState<StoreLogoUploader> {
  File? _selectedFile;

  @override
  void initState() {
    super.initState();
    _selectedFile = widget.initialImage;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      final file = File(pickedFile.path);
      setState(() {
        _selectedFile = file;
      });
      widget.onChanged(file);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 60,
          backgroundColor: AppColors.surface,
          backgroundImage: _selectedFile != null
              ? FileImage(_selectedFile!)
              : null,
          child: _selectedFile == null
              ? Icon(
                  Icons.store,
                  size: 50,
                  color: AppColors.textSecondary,
                )
              : null,
        ),

        const SizedBox(height: AppDimensions.paddingM),

        ElevatedButton.icon(
          onPressed: _pickImage,
          icon: const Icon(Icons.upload),
          label: Text(AppStrings.selectStoreLogo),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingXL,
              vertical: AppDimensions.paddingM,
            ),
          ),
        ),

        const SizedBox(height: AppDimensions.paddingS),

        Text(
          _selectedFile != null
              ? AppStrings.logoSelected
              : AppStrings.pleaseSelectImage,
          style: TextStyle(
            color: _selectedFile != null
                ? AppColors.success
                : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}