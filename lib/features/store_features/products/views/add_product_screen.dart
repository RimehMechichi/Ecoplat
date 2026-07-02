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
  final _stockQuantityController = TextEditingController(text: '1');
  final _lowStockAmountController = TextEditingController();
  final _brandController = TextEditingController();
  final _tagsController = TextEditingController();
  final _skuController = TextEditingController();
  final _purchaseNoteController = TextEditingController();
  final _saleStartController = TextEditingController();
  final _saleEndController = TextEditingController();

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  List<Category> _categories = [];
  Category? _selectedCategory;
  bool _isLoadingCategories = true;

  bool _downloadable = false;
  bool _virtual = false;
  bool _manageStock = true;
  String _stockStatus = 'instock';
  String _backorders = 'no';
  bool _soldIndividually = false;
  String _productStatus = 'publish';
  String _catalogVisibility = 'visible';
  bool _reviewsAllowed = true;
  DateTime? _saleStartDate;
  DateTime? _saleEndDate;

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
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
      });
    } catch (e) {
      logger.e("Error loading categories: $e");
      if (!mounted) return;
      setState(() {
        _isLoadingCategories = false;
      });
      SnackbarService.showError(context, AppStrings.errorLoadingCategories);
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

  Future<void> _pickSaleDate({required bool isStart}) async {
    final initialDate =
        (isStart ? _saleStartDate : _saleEndDate) ?? DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );

    if (selectedDate == null || !mounted) return;

    setState(() {
      if (isStart) {
        _saleStartDate = selectedDate;
        _saleStartController.text = _formatDisplayDate(selectedDate);
      } else {
        _saleEndDate = selectedDate;
        _saleEndController.text = _formatDisplayDate(selectedDate);
      }
    });
  }

  String _formatDisplayDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  String _formatApiDate(DateTime date, {bool endOfDay = false}) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final time = endOfDay ? '23:59:59' : '00:00:00';
    return '${date.year}-$month-${day}T$time';
  }

  List<String> _tagsFromInput() {
    return _tagsController.text
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();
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

    if ((_saleStartDate != null || _saleEndDate != null) &&
        _salePriceController.text.trim().isEmpty) {
      SnackbarService.showError(
        context,
        'Ajoutez un prix promotionnel pour planifier une promotion.',
      );
      return;
    }

    if (_saleStartDate != null &&
        _saleEndDate != null &&
        _saleEndDate!.isBefore(_saleStartDate!)) {
      SnackbarService.showError(
        context,
        'La date de fin promotion doit etre apres la date de debut.',
      );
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

      final stockQuantity = _manageStock
          ? int.parse(_stockQuantityController.text.trim())
          : null;
      final resolvedStockStatus = _manageStock && (stockQuantity ?? 0) <= 0
          ? 'outofstock'
          : _stockStatus;

      // 2. Create Product
      final Map<String, dynamic> productData = {
        'name': _nameController.text.trim(),
        'price': _priceController.text.trim(),
        'regular_price': _priceController.text.trim(),
        'description': _descriptionController.text.trim(),
        'short_description': _shortDescriptionController.text.trim(),
        'categories': [
          {'id': _selectedCategory!.id},
        ],
        'images': [
          {'id': imageId},
        ],
        'status': _productStatus,
        'type': 'simple',
        'downloadable': _downloadable,
        'virtual': _virtual,
        'catalog_visibility': _catalogVisibility,
        'reviews_allowed': _reviewsAllowed,
        'manage_stock': _manageStock,
        'stock_status': resolvedStockStatus,
        'backorders': _backorders,
        'sold_individually': _soldIndividually,
      };

      if (_skuController.text.trim().isNotEmpty) {
        productData['sku'] = _skuController.text.trim();
      }

      if (_salePriceController.text.trim().isNotEmpty) {
        productData['sale_price'] = _salePriceController.text.trim();
        if (_saleStartDate != null) {
          productData['date_on_sale_from'] = _formatApiDate(_saleStartDate!);
        }
        if (_saleEndDate != null) {
          productData['date_on_sale_to'] = _formatApiDate(
            _saleEndDate!,
            endOfDay: true,
          );
        }
      }

      if (_manageStock) {
        productData['stock_quantity'] = stockQuantity;

        if (_lowStockAmountController.text.trim().isNotEmpty) {
          productData['low_stock_amount'] = int.parse(
            _lowStockAmountController.text.trim(),
          );
        }
      }

      if (_purchaseNoteController.text.trim().isNotEmpty) {
        productData['purchase_note'] = _purchaseNoteController.text.trim();
      }

      final tags = _tagsFromInput();
      if (tags.isNotEmpty) {
        productData['tags'] = tags.map((tag) => {'name': tag}).toList();
      }

      if (_brandController.text.trim().isNotEmpty) {
        productData['meta_data'] = [
          {'key': '_ecoplat_brand', 'value': _brandController.text.trim()},
        ];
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

                    SwitchListTile(
                      title: const Text('Downloadable'),
                      value: _downloadable,
                      onChanged: (value) =>
                          setState(() => _downloadable = value),
                      activeThumbColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                    ),
                    SwitchListTile(
                      title: const Text('Virtual'),
                      value: _virtual,
                      onChanged: (value) => setState(() => _virtual = value),
                      activeThumbColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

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

                    Row(
                      children: [
                        Expanded(
                          child: _buildDateField(
                            controller: _saleStartController,
                            label: 'Debut promotion',
                            onTap: () => _pickSaleDate(isStart: true),
                          ),
                        ),
                        const SizedBox(width: AppDimensions.paddingM),
                        Expanded(
                          child: _buildDateField(
                            controller: _saleEndController,
                            label: 'Fin promotion',
                            onTap: () => _pickSaleDate(isStart: false),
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

                    CustomTextField(
                      controller: _brandController,
                      label: 'Brand',
                      hint: 'Nom de la marque',
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    CustomTextField(
                      controller: _tagsController,
                      label: 'Tags',
                      hint: 'tag1, tag2, tag3',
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

                    CustomTextField(
                      controller: _skuController,
                      label: 'SKU',
                      hint: 'Stock Keeping Unit',
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    DropdownButtonFormField<String>(
                      initialValue: _stockStatus,
                      decoration: const InputDecoration(
                        labelText: 'Stock Status',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'instock',
                          child: Text('In Stock'),
                        ),
                        DropdownMenuItem(
                          value: 'outofstock',
                          child: Text('Out of Stock'),
                        ),
                        DropdownMenuItem(
                          value: 'onbackorder',
                          child: Text('On Backorder'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _stockStatus = value);
                        }
                      },
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    SwitchListTile(
                      title: const Text('Enable product stock management'),
                      value: _manageStock,
                      onChanged: (value) =>
                          setState(() => _manageStock = value),
                      activeThumbColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    if (_manageStock) ...[
                      CustomTextField(
                        controller: _stockQuantityController,
                        label: AppStrings.stockQuantity,
                        hint: AppStrings.stockQuantityHint,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final quantity = int.tryParse(value?.trim() ?? '');
                          if (quantity == null || quantity < 0) {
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
                        initialValue: _backorders,
                        decoration: const InputDecoration(
                          labelText: 'Backorders',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'no',
                            child: Text('Do not allow'),
                          ),
                          DropdownMenuItem(
                            value: 'notify',
                            child: Text('Allow, but notify customer'),
                          ),
                          DropdownMenuItem(value: 'yes', child: Text('Allow')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _backorders = value);
                          }
                        },
                      ),
                      const SizedBox(height: AppDimensions.paddingM),
                    ],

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
                    Text('Other Options', style: AppTextStyles.headline6),
                    const SizedBox(height: AppDimensions.paddingM),

                    DropdownButtonFormField<String>(
                      initialValue: _productStatus,
                      decoration: const InputDecoration(
                        labelText: 'Product Status',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'publish',
                          child: Text('Online'),
                        ),
                        DropdownMenuItem(
                          value: 'pending',
                          child: Text('Pending Review'),
                        ),
                        DropdownMenuItem(value: 'draft', child: Text('Draft')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _productStatus = value);
                        }
                      },
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    DropdownButtonFormField<String>(
                      initialValue: _catalogVisibility,
                      decoration: const InputDecoration(
                        labelText: 'Visibility',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'visible',
                          child: Text('Visible'),
                        ),
                        DropdownMenuItem(
                          value: 'catalog',
                          child: Text('Catalog only'),
                        ),
                        DropdownMenuItem(
                          value: 'search',
                          child: Text('Search only'),
                        ),
                        DropdownMenuItem(
                          value: 'hidden',
                          child: Text('Hidden'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _catalogVisibility = value);
                        }
                      },
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    CustomTextField(
                      controller: _purchaseNoteController,
                      label: 'Purchase Note',
                      hint: 'Message envoye au client apres achat',
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    SwitchListTile(
                      title: const Text('Enable product reviews'),
                      value: _reviewsAllowed,
                      onChanged: (value) =>
                          setState(() => _reviewsAllowed = value),
                      activeThumbColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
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

  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
    required VoidCallback onTap,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixIcon: controller.text.isEmpty
            ? const Icon(Icons.calendar_today_outlined)
            : IconButton(
                onPressed: () {
                  setState(() {
                    if (controller == _saleStartController) {
                      _saleStartDate = null;
                    } else {
                      _saleEndDate = null;
                    }
                    controller.clear();
                  });
                },
                icon: const Icon(Icons.close),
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
    _brandController.dispose();
    _tagsController.dispose();
    _skuController.dispose();
    _purchaseNoteController.dispose();
    _saleStartController.dispose();
    _saleEndController.dispose();
    super.dispose();
  }
}
