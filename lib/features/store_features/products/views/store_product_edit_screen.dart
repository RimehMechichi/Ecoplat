// lib/features/store_features/products/views/store_product_edit_screen.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ecoplat/core/core.dart';
import 'package:ecoplat/features/store_features/products/models/product.dart';
import 'package:ecoplat/features/store_features/products/controller/store_products_controller.dart';

class StoreProductEditScreen extends ConsumerStatefulWidget {
  final Product product;

  const StoreProductEditScreen({super.key, required this.product});

  @override
  ConsumerState<StoreProductEditScreen> createState() =>
      _StoreProductEditScreenState();
}

class _StoreProductEditScreenState
    extends ConsumerState<StoreProductEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _regularPriceController;
  late TextEditingController _salePriceController;
  late TextEditingController _shortDescriptionController;
  late TextEditingController _descriptionController;
  late TextEditingController _stockQuantityController;
  late TextEditingController _lowStockAmountController;

  String _status = 'publish';

  bool _manageStock = false;
  String _stockStatus = 'instock';
  String _backorders = 'no';
  bool _soldIndividually = false;

  List<ProductImage> _existingImages = [];
  final List<File> _newImages = [];
  final ImagePicker _picker = ImagePicker();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameController = TextEditingController(text: p.name);
    _regularPriceController = TextEditingController(text: p.regularPrice);
    _salePriceController = TextEditingController(text: p.salePrice ?? '');
    _shortDescriptionController = TextEditingController(
      text: p.cleanShortDescription,
    );
    _descriptionController = TextEditingController(text: p.cleanDescription);
    _stockQuantityController = TextEditingController(
      text: p.stockQuantity?.toString() ?? '',
    );
    _lowStockAmountController = TextEditingController(
      text: p.lowStockAmount?.toString() ?? '',
    );

    _status = p.status;
    _stockStatus = p.stockStatus;
    _manageStock = p.manageStock;
    _backorders = p.backorders;
    _soldIndividually = p.soldIndividually;
    _existingImages = List.from(p.images);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _regularPriceController.dispose();
    _salePriceController.dispose();
    _shortDescriptionController.dispose();
    _descriptionController.dispose();
    _stockQuantityController.dispose();
    _lowStockAmountController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final List<XFile> pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      setState(() {
        _newImages.addAll(pickedFiles.map((file) => File(file.path)));
      });
    }
  }

  void _removeExistingImage(ProductImage image) {
    setState(() {
      _existingImages.remove(image);
    });
  }

  void _removeNewImage(File file) {
    setState(() {
      _newImages.remove(file);
    });
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final controller = ref.read(storeProductsControllerProvider.notifier);

      final updateData = {
        'name': _nameController.text.trim(),
        'regular_price': _regularPriceController.text.trim(),
        'sale_price': _salePriceController.text.trim(),
        'short_description': _shortDescriptionController.text.trim(),
        'description': _descriptionController.text.trim(),
        'status': _status,
        'manage_stock': _manageStock,
        'stock_status': _stockStatus,
        'backorders': _backorders,
        'sold_individually': _soldIndividually,
      };

      if (_manageStock && _stockQuantityController.text.isNotEmpty) {
        updateData['stock_quantity'] = int.parse(_stockQuantityController.text);
      }

      if (_lowStockAmountController.text.isNotEmpty) {
        updateData['low_stock_amount'] = int.parse(
          _lowStockAmountController.text,
        );
      }

      await controller.updateProductWithImages(
        productId: widget.product.id,
        updateData: updateData,
        newImages: _newImages,
        existingImageIds: _existingImages.map((e) => e.id).toList(),
      );

      if (mounted) {
        SnackbarService.showSuccess(context, AppStrings.productUpdatedSuccess);
        Navigator.pop(context);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        SnackbarService.showError(context, '${AppStrings.errorUpdatingProduct}: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Wrapper method for CustomButton - converts async to void
  void _onSavePressed() {
    if (!_isLoading) {
      _saveProduct();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.editProduct,
          style: AppTextStyles.headline5,
        ),
        centerTitle: true,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Images Section
              Text(
                AppStrings.productImages,
                style: AppTextStyles.headline6,
              ),
              const SizedBox(height: AppDimensions.paddingS),
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ..._existingImages.map(
                      (img) => _buildExistingImageItem(img),
                    ),
                    ..._newImages.map((file) => _buildNewImageItem(file)),
                    _buildAddImageButton(),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.paddingXL),

              // Basic Info
              CustomTextField(
                controller: _nameController,
                label: AppStrings.productName,
                hint: AppStrings.productNameHint,
                validator: (v) => v == null || v.isEmpty ? AppStrings.fieldRequired : null,
              ),
              const SizedBox(height: AppDimensions.paddingM),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _regularPriceController,
                      label: AppStrings.regularPrice,
                      hint: AppStrings.priceHint,
                      keyboardType: TextInputType.number,
                      validator: (v) => v == null || v.isEmpty ? AppStrings.fieldRequired : null,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.paddingM),
                  Expanded(
                    child: CustomTextField(
                      controller: _salePriceController,
                      label: AppStrings.salePrice,
                      hint: AppStrings.optional,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.paddingM),

              // Status
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: AppStrings.productStatus,
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'publish', child: Text(AppStrings.published)),
                  DropdownMenuItem(value: 'pending', child: Text(AppStrings.pending)),
                  DropdownMenuItem(value: 'draft', child: Text(AppStrings.draft)),
                ],
                onChanged: (v) => setState(() => _status = v!),
              ),
              const SizedBox(height: AppDimensions.paddingXL),

              CustomTextField(
                controller: _shortDescriptionController,
                label: AppStrings.shortDescription,
                hint: AppStrings.shortDescriptionHint,
                maxLines: 3,
              ),
              const SizedBox(height: AppDimensions.paddingM),

              CustomTextField(
                controller: _descriptionController,
                label: AppStrings.productDescription,
                hint: AppStrings.descriptionHint,
                maxLines: 6,
              ),
              const SizedBox(height: AppDimensions.paddingXL),

              // Stock Management
              const Divider(),
              const SizedBox(height: AppDimensions.paddingM),
              Text(
                AppStrings.stockManagement,
                style: AppTextStyles.headline6,
              ),
              const SizedBox(height: AppDimensions.paddingM),

              SwitchListTile(
                title: Text(AppStrings.manageStock, style: AppTextStyles.bodyMedium),
                subtitle: Text(AppStrings.manageStockSubtitle, style: AppTextStyles.bodySmall),
                value: _manageStock,
                onChanged: (value) {
                  setState(() {
                    _manageStock = value;
                  });
                },
                activeThumbColor: AppColors.primary,
              ),
              const SizedBox(height: AppDimensions.paddingM),

              if (_manageStock) ...[
                CustomTextField(
                  controller: _stockQuantityController,
                  label: AppStrings.stockQuantity,
                  hint: AppStrings.stockQuantityHint,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (_manageStock && (value == null || value.isEmpty)) {
                      return AppStrings.pleaseEnterStockQuantity;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDimensions.paddingM),

                CustomTextField(
                  controller: _lowStockAmountController,
                  label: AppStrings.lowStockThreshold,
                  hint: AppStrings.lowStockThresholdHint,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: AppDimensions.paddingM),

                DropdownButtonFormField<String>(
                  initialValue: _stockStatus,
                  decoration: const InputDecoration(
                    labelText: AppStrings.stockStatus,
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'instock', child: Text(AppStrings.inStock)),
                    DropdownMenuItem(value: 'outofstock', child: Text(AppStrings.outOfStock)),
                    DropdownMenuItem(value: 'onbackorder', child: Text(AppStrings.onBackorder)),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _stockStatus = value!;
                    });
                  },
                ),
                const SizedBox(height: AppDimensions.paddingM),

                DropdownButtonFormField<String>(
                  initialValue: _backorders,
                  decoration: const InputDecoration(
                    labelText: AppStrings.backorders,
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'no', child: Text(AppStrings.backordersNo)),
                    DropdownMenuItem(value: 'notify', child: Text(AppStrings.backordersNotify)),
                    DropdownMenuItem(value: 'yes', child: Text(AppStrings.backordersYes)),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _backorders = value!;
                    });
                  },
                ),
                const SizedBox(height: AppDimensions.paddingM),
              ],

              CheckboxListTile(
                title: Text(AppStrings.soldIndividually, style: AppTextStyles.bodyMedium),
                subtitle: Text(AppStrings.soldIndividuallySubtitle, style: AppTextStyles.bodySmall),
                value: _soldIndividually,
                onChanged: (value) {
                  setState(() {
                    _soldIndividually = value ?? false;
                  });
                },
                activeColor: AppColors.primary,
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: CustomButton(
          text: _isLoading ? AppStrings.saving : AppStrings.saveChanges,
          onPressed: _onSavePressed, // Use the wrapper method instead of async
          isLoading: _isLoading,
          icon: _isLoading ? null : Icons.save,
        ),
      ),
    );
  }

  Widget _buildExistingImageItem(ProductImage image) {
    return Stack(
      children: [
        Container(
          width: 100,
          margin: const EdgeInsets.only(right: AppDimensions.paddingS),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            image: DecorationImage(
              image: NetworkImage(image.src),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          right: 4,
          top: 4,
          child: GestureDetector(
            onTap: () => _removeExistingImage(image),
            child: const CircleAvatar(
              radius: 10,
              backgroundColor: AppColors.error,
              child: Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNewImageItem(File file) {
    return Stack(
      children: [
        Container(
          width: 100,
          margin: const EdgeInsets.only(right: AppDimensions.paddingS),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.primary),
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            image: DecorationImage(image: FileImage(file), fit: BoxFit.cover),
          ),
        ),
        Positioned(
          right: 4,
          top: 4,
          child: GestureDetector(
            onTap: () => _removeNewImage(file),
            child: const CircleAvatar(
              radius: 10,
              backgroundColor: AppColors.error,
              child: Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddImageButton() {
    return GestureDetector(
      onTap: _pickImages,
      child: Container(
        width: 100,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppDimensions.radiusS),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(Icons.add_a_photo, color: AppColors.textHint),
      ),
    );
  }
}