import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/snackbar_service.dart';

class ImagePickerHelper {
  // Maximum image dimensions (as double for image_picker)
  static const double defaultMaxWidth = 1024.0;
  static const double defaultMaxHeight = 1024.0;
  static const int defaultQuality = 85;
  
  static Future<File?> pickImageFromGallery({
    required BuildContext context,
    double? maxWidth = defaultMaxWidth,
    double? maxHeight = defaultMaxHeight,
    int quality = defaultQuality,
  }) async {
    return _pickImage(
      context: context,
      source: ImageSource.gallery,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      quality: quality,
    );
  }
  
  static Future<File?> pickImageFromCamera({
    required BuildContext context,
    double? maxWidth = defaultMaxWidth,
    double? maxHeight = defaultMaxHeight,
    int quality = defaultQuality,
  }) async {
    return _pickImage(
      context: context,
      source: ImageSource.camera,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      quality: quality,
    );
  }
  
  static Future<File?> _pickImage({
    required BuildContext context,
    required ImageSource source,
    double? maxWidth = defaultMaxWidth,
    double? maxHeight = defaultMaxHeight,
    int quality = defaultQuality,
  }) async {
    final picker = ImagePicker();
    
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        imageQuality: quality,
      );
      
      if (pickedFile != null) {
        return File(pickedFile.path);
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (context.mounted) {
        SnackbarService.showError(
          context, 
          'Erreur lors de la sélection de l\'image. Veuillez réessayer.',
        );
      }
    }
    
    return null;
  }
  
  static Future<File?> showImageSourceDialog(BuildContext context) async {
    return showDialog<File?>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'Choisir une image',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(),
            ListTile(
              leading: const Icon(Icons.photo_library, size: 28),
              title: const Text(
                'Galerie',
                style: TextStyle(fontSize: 16),
              ),
              onTap: () async {
                // Close dialog first, then pick image
                Navigator.pop(dialogContext);
                
                final file = await pickImageFromGallery(context: context);
                if (context.mounted && file != null) {
                  // Return the file to the caller
                  Navigator.pop(context, file);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, size: 28),
              title: const Text(
                'Appareil photo',
                style: TextStyle(fontSize: 16),
              ),
              onTap: () async {
                // Close dialog first, then pick image
                Navigator.pop(dialogContext);
                
                final file = await pickImageFromCamera(context: context);
                if (context.mounted && file != null) {
                  // Return the file to the caller
                  Navigator.pop(context, file);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
  
  // Helper method to check if file size is within limit
  static bool isImageSizeValid(File imageFile, {int maxSizeInMB = 5}) {
    final sizeInBytes = imageFile.lengthSync();
    final sizeInMB = sizeInBytes / (1024 * 1024);
    return sizeInMB <= maxSizeInMB;
  }
  
  // Helper method to get human-readable file size
  static String getFormattedFileSize(File imageFile) {
    final sizeInBytes = imageFile.lengthSync();
    if (sizeInBytes < 1024) {
      return '$sizeInBytes B';
    } else if (sizeInBytes < 1024 * 1024) {
      return '${(sizeInBytes / 1024).toStringAsFixed(2)} KB';
    } else {
      return '${(sizeInBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
  }
}