import 'dart:io';
import 'package:ecoplat/core/core.dart';
import 'package:ecoplat/features/store_features/products/models/category.dart';
import 'package:ecoplat/features/store_features/tab_navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _salePriceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _shortDescriptionController = TextEditingController();
  final _stockQuantityController = TextEditingController();
  final _lowStockAmountController = TextEditingController();

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  List<Category> _categories = [];
  Category? _selectedCategory;
  bool _isLoadingCategories = true;

  // Stock management fields
  bool _manageStock = false;
  String _stockStatus = 'instock';
  String _backorders = 'no';
  bool _soldIndividually = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await ref
          .read(categoryServiceProvider)
          .getCategories();
      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
      });
    } catch (e) {
      logger.e("Error loading categories: $e");
      setState(() {
        _isLoadingCategories = false;
      });
      if (mounted) {
        SnackbarService.showError(context, AppStrings.errorLoadingCategories);
      }
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null && mounted) {
      setState(() {
        _imageFile = File(image.path);
      });
    }
  }

  Future<void> _submitProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (_imageFile == null) {
      SnackbarService.showError(context, AppStrings.pleaseSelectImage);
      return;
    }

    if (_selectedCategory == null) {
      SnackbarService.showError(context, AppStrings.pleaseSelectCategory);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // ✅ FIXED: Get token directly from AuthLocalStorage
      final token = await AuthLocalStorage.getToken();
      if (token == null || token.isEmpty) {
        throw Exception(AppStrings.userNotLoggedIn);
      }

      // 1. Upload Image using BaseService.uploadFile
      final response = await ref
          .read(storeServiceProvider)
          .uploadFile(
            'https://ecoplat.tn/wp-json/wp/v2/media',
            filePath: _imageFile!.path,
            fieldName: 'file',
            token: token, // ✅ Use token directly
          );

      final imageId = response.data['id'] as int;

      // 2. Create Product
      final Map<String, dynamic> productData = {
        'name': _nameController.text,
        'price': _priceController.text,
        'regular_price': _priceController.text,
        'description': _descriptionController.text,
        'short_description': _shortDescriptionController.text,
        'categories': [
          {'id': _selectedCategory!.id},
        ],
        'images': [
          {'id': imageId},
        ],
        'status': 'publish',
        'type': 'simple',
        'manage_stock': _manageStock,
        'stock_status': _stockStatus,
        'backorders': _backorders,
        'sold_individually': _soldIndividually,
      };

      if (_salePriceController.text.isNotEmpty) {
        productData['sale_price'] = _salePriceController.text;
      }

      if (_manageStock && _stockQuantityController.text.isNotEmpty) {
        productData['stock_quantity'] = int.parse(
          _stockQuantityController.text,
        );
      }

      if (_lowStockAmountController.text.isNotEmpty) {
        productData['low_stock_amount'] = int.parse(
          _lowStockAmountController.text,
        );
      }

      final product = await ref
          .read(productServiceProvider)
          .createProduct(productData, token); // ✅ Use token directly

      final authResponse = ref.read(signInControllerProvider).authResponse;
      final savedStoreId = await AuthLocalStorage.getStoreId();
      final storeId = product.store.id != 0
          ? product.store.id.toString()
          : savedStoreId ?? authResponse?.userId.toString() ?? '';
      final savedStoreName = await AuthLocalStorage.getUserDisplayName();
      final storeName = product.store.storeName.isNotEmpty
          ? product.store.storeName
          : savedStoreName ??
                authResponse?.userDisplayName ??
                AppStrings.unknownStore;

      await ref
          .read(notificationServiceProvider)
          .notifyCustomersNewProduct(
            token: token,
            productName: product.name,
            storeName: storeName,
            productId: product.id.toString(),
            storeId: storeId,
          );

      if (!mounted) return;

      SnackbarService.showSuccess(context, AppStrings.productAddedSuccess);

      ref.read(navIndexProvider.notifier).state = 2;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const TabNavigatorStore()),
      );
    } catch (e) {
      logger.e("Erreur lors de l'ajout du produit: $e");
      if (!mounted) return;

      final errorMessage = e.toString().replaceAll("Exception: ", "");
      SnackbarService.showError(
        context,
        '${AppStrings.errorAddingProduct}: $errorMessage',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.newProduct, style: AppTextStyles.headline5),
        centerTitle: true,
        elevation: 0,
      ),
      body: _isLoading
          ? const LoadingWidget(message: AppStrings.addingProduct)
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.paddingL),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Image Picker
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 150,
                        width: 150,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusL,
                          ),
                          border: Border.all(color: AppColors.border),
                          image: _imageFile != null
                              ? DecorationImage(
                                  image: FileImage(_imageFile!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: _imageFile == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_a_photo,
                                    size: AppDimensions.iconXL,
                                    color: AppColors.textHint,
                                  ),
                                  const SizedBox(
                                    height: AppDimensions.paddingS,
                                  ),
                                  Text(
                                    AppStrings.tapToAddImage,
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textHint,
                                    ),
                                  ),
                                ],
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.paddingL),

                    // Name
                    CustomTextField(
                      controller: _nameController,
                      label: AppStrings.productName,
                      hint: AppStrings.productNameHint,
                      validator: (value) => value == null || value.isEmpty
                          ? AppStrings.fieldRequired
                          : null,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    // Price and Sale Price Row
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _priceController,
                            label: AppStrings.price,
                            hint: AppStrings.priceHint,
                            keyboardType: TextInputType.number,
                            validator: (value) => value == null || value.isEmpty
                                ? AppStrings.fieldRequired
                                : null,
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

                    // Category Dropdown
                    DropdownButtonFormField<Category>(
                      initialValue: _selectedCategory,
                      decoration: const InputDecoration(
                        labelText: AppStrings.category,
                        border: OutlineInputBorder(),
                      ),
                      items: _categories.map((Category category) {
                        return DropdownMenuItem<Category>(
                          value: category,
                          child: Text(category.name),
                        );
                      }).toList(),
                      onChanged: (Category? newValue) {
                        setState(() {
                          _selectedCategory = newValue;
                        });
                      },
                      validator: (value) => value == null
                          ? AppStrings.pleaseSelectCategory
                          : null,
                      hint: _isLoadingCategories
                          ? Text(AppStrings.loadingCategories)
                          : Text(AppStrings.selectCategory),
                    ),
                    const SizedBox(height: AppDimensions.paddingL),

                    // Short Description
                    CustomTextField(
                      controller: _shortDescriptionController,
                      label: AppStrings.shortDescription,
                      hint: AppStrings.shortDescriptionHint,
                      maxLines: 2,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    // Description
                    CustomTextField(
                      controller: _descriptionController,
                      label: AppStrings.productDescription,
                      hint: AppStrings.descriptionHint,
                      maxLines: 5,
                      validator: (value) => value == null || value.isEmpty
                          ? AppStrings.fieldRequired
                          : null,
                    ),
                    const SizedBox(height: AppDimensions.paddingL),

                    // Stock Management Section
                    const Divider(),
                    const SizedBox(height: AppDimensions.paddingM),
                    Text(
                      AppStrings.stockManagement,
                      style: AppTextStyles.headline6,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    // Manage Stock Toggle
                    SwitchListTile(
                      title: Text(
                        AppStrings.manageStock,
                        style: AppTextStyles.bodyMedium,
                      ),
                      subtitle: Text(
                        AppStrings.manageStockSubtitle,
                        style: AppTextStyles.bodySmall,
                      ),
                      value: _manageStock,
                      onChanged: (value) {
                        setState(() {
                          _manageStock = value;
                        });
                      },
                      activeThumbColor: AppColors.primary,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    // Stock Quantity (shown only when manage_stock is true)
                    if (_manageStock) ...[
                      CustomTextField(
                        controller: _stockQuantityController,
                        label: AppStrings.stockQuantity,
                        hint: AppStrings.stockQuantityHint,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (_manageStock &&
                              (value == null || value.isEmpty)) {
                            return AppStrings.pleaseEnterStockQuantity;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppDimensions.paddingM),

                      // Low Stock Threshold
                      CustomTextField(
                        controller: _lowStockAmountController,
                        label: AppStrings.lowStockThreshold,
                        hint: AppStrings.lowStockThresholdHint,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: AppDimensions.paddingM),

                      // Stock Status Dropdown
                      DropdownButtonFormField<String>(
                        initialValue: _stockStatus,
                        decoration: const InputDecoration(
                          labelText: AppStrings.stockStatus,
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'instock',
                            child: Text(AppStrings.inStock),
                          ),
                          DropdownMenuItem(
                            value: 'outofstock',
                            child: Text(AppStrings.outOfStock),
                          ),
                          DropdownMenuItem(
                            value: 'onbackorder',
                            child: Text(AppStrings.onBackorder),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _stockStatus = value!;
                          });
                        },
                      ),
                      const SizedBox(height: AppDimensions.paddingM),

                      // Backorders Dropdown
                      DropdownButtonFormField<String>(
                        initialValue: _backorders,
                        decoration: const InputDecoration(
                          labelText: AppStrings.backorders,
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'no',
                            child: Text(AppStrings.backordersNo),
                          ),
                          DropdownMenuItem(
                            value: 'notify',
                            child: Text(AppStrings.backordersNotify),
                          ),
                          DropdownMenuItem(
                            value: 'yes',
                            child: Text(AppStrings.backordersYes),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _backorders = value!;
                          });
                        },
                      ),
                      const SizedBox(height: AppDimensions.paddingM),
                    ],

                    // Sold Individually Checkbox
                    CheckboxListTile(
                      title: Text(
                        AppStrings.soldIndividually,
                        style: AppTextStyles.bodyMedium,
                      ),
                      subtitle: Text(
                        AppStrings.soldIndividuallySubtitle,
                        style: AppTextStyles.bodySmall,
                      ),
                      value: _soldIndividually,
                      onChanged: (value) {
                        setState(() {
                          _soldIndividually = value ?? false;
                        });
                      },
                      activeColor: AppColors.primary,
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    const SizedBox(height: AppDimensions.paddingL),

                    const Divider(),
                    const SizedBox(height: AppDimensions.paddingM),

                    // Submit Button
                    CustomButton(
                      text: AppStrings.addProduct,
                      onPressed: _submitProduct,
                      isLoading: _isLoading,
                      icon: Icons.add,
                    ),
                    const SizedBox(height: AppDimensions.paddingL),
                  ],
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _salePriceController.dispose();
    _descriptionController.dispose();
    _shortDescriptionController.dispose();
    _stockQuantityController.dispose();
    _lowStockAmountController.dispose();
    super.dispose();
  }
}
