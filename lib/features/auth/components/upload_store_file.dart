



import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';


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
        // Preview
        CircleAvatar(
          radius: 60,
          backgroundColor: Colors.grey[200],
          backgroundImage: _selectedFile != null
              ? FileImage(_selectedFile!)
              : null,
          child: _selectedFile == null
              ? const Icon(Icons.store, size: 50, color: Colors.grey)
              : null,
        ),

        const SizedBox(height: 16),

        // Upload button
        ElevatedButton.icon(
          onPressed: _pickImage,
          icon: const Icon(Icons.upload),
          label: const Text("Upload Store Logo"),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),

        const SizedBox(height: 8),

        Text(
          _selectedFile != null
              ? 'Logo selected ✓'
              : 'Please select a logo image',
          style: TextStyle(
            color: _selectedFile != null ? Colors.green : Colors.grey[600],
          ),
        ),
      ],
    );
  }
}