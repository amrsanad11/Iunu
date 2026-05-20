import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:iunudash/controller/products/products_controller.dart';
import 'package:iunudash/controller/categories/categories_controller.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/theme/app_colors.dart';
import 'package:iunudash/core/theme/app_text_styles.dart';

class EditProductScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const EditProductScreen({Key? key, required this.product}) : super(key: key);

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _quantityController;
  late TextEditingController _categoryIdController;
  late TextEditingController _brandController;
  late TextEditingController _shortDescriptionController;
  late TextEditingController _compareAtPriceController;
  late TextEditingController _tagsController;
  late TextEditingController _barcodeController;
  late TextEditingController _skuController;
  List<XFile?> _selectedImages = [];
  late final CategoriesController _categoriesController;

  @override
  void initState() {
    super.initState();
    _categoriesController = Get.isRegistered<CategoriesController>()
        ? Get.find<CategoriesController>()
        : Get.put(CategoriesController());
    _nameController = TextEditingController(
      text: widget.product['name'] ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.product['description'] ?? '',
    );
    _priceController = TextEditingController(
      text: widget.product['price']?.toString() ?? '',
    );
    _quantityController = TextEditingController(
      text: widget.product['quantity']?.toString() ?? '',
    );
    _categoryIdController = TextEditingController(
      text: widget.product['category_id'] ?? '',
    );
    _brandController = TextEditingController(
      text: widget.product['brand'] ?? '',
    );
    _shortDescriptionController = TextEditingController(
      text: widget.product['short_description'] ?? '',
    );
    _compareAtPriceController = TextEditingController(
      text: widget.product['compare_at_price']?.toString() ?? '',
    );
    _tagsController = TextEditingController(
      text: widget.product['tags'] ?? '',
    );
    _barcodeController = TextEditingController(
      text: widget.product['barcode'] ?? '',
    );
    _skuController = TextEditingController(
      text: widget.product['sku'] ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _categoryIdController.dispose();
    _brandController.dispose();
    _shortDescriptionController.dispose();
    _compareAtPriceController.dispose();
    _tagsController.dispose();
    _barcodeController.dispose();
    _skuController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();
    setState(() {
      _selectedImages = images;
    });
  }

  void _updateProduct() {
    if (_formKey.currentState!.validate()) {
      Get.find<ProductsController>().updateProduct(
        widget.product['id'],
        {
          'name': _nameController.text,
          'description': _descriptionController.text,
          'price': double.tryParse(_priceController.text) ?? 0,
          'quantity': int.tryParse(_quantityController.text) ?? 0,
          'category_id': _categoryIdController.text,
          'brand': _brandController.text,
          'short_description': _shortDescriptionController.text,
          'compare_at_price': double.tryParse(_compareAtPriceController.text) ?? 0,
          'tags': _tagsController.text,
          'images': _selectedImages,
          'barcode': _barcodeController.text,
          'sku': _skuController.text,
        },
      );
      Future.delayed(const Duration(milliseconds: 500), () {
        Get.back();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Product', style: AppTextStyles.bodyMedium),
        elevation: 0,
      ),
      body: GetBuilder<ProductsController>(
        builder: (controller) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Update Product Details',
                  style: AppTextStyles.bodyLarge,
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: _pickImages,
                  child: Container(
                    width: double.infinity,
                    height: 120,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary, width: 2),
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.background.withOpacity(0.1),
                    ),
                    child: _selectedImages.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.image,
                                    color: AppColors.primary, size: 40),
                                const SizedBox(height: 4),
                                Text('Tap to change images',
                                    style: AppTextStyles.bodySmall),
                              ],
                            ),
                          )
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _selectedImages.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.all(4),
                                child: Stack(
                                  children: [
                                    Container(
                                      width: 100,
                                      height: 100,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: AppColors.background,
                                      ),
                                      child: Icon(Icons.image,
                                          color: AppColors.primary),
                                    ),
                                    Positioned(
                                      top: -8,
                                      right: -8,
                                      child: IconButton(
                                        icon: const Icon(Icons.close,
                                            color: Colors.red),
                                        onPressed: () {
                                          setState(() {
                                            _selectedImages.removeAt(index);
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Product Name',
                    hintText: 'Enter product name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.shopping_bag),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Product name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    hintText: 'Enter product description',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.description),
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Description is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _shortDescriptionController,
                  decoration: InputDecoration(
                    labelText: 'Short Description',
                    hintText: 'Enter short description',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        decoration: InputDecoration(
                          labelText: 'Price',
                          hintText: '0.00',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.attach_money),
                        ),
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Price is required';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _compareAtPriceController,
                        decoration: InputDecoration(
                          labelText: 'Compare Price',
                          hintText: '0.00',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _quantityController,
                        decoration: InputDecoration(
                          labelText: 'Quantity',
                          hintText: '0',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.layers),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Quantity is required';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: GetBuilder<CategoriesController>(
                        init: _categoriesController,
                        builder: (categoriesController) {
                          if (categoriesController.statusRequest == StatusRequest.loading) {
                            return const Center(
                              child: CircularProgressIndicator(color: AppColors.primary),
                            );
                          }
                           if (categoriesController.categories.isEmpty) {
                            return TextFormField(
                              controller: _categoryIdController,
                              decoration: InputDecoration(
                                labelText: 'Category ID',
                                hintText: 'No categories. Enter ID manually',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Category ID is required';
                                }
                                return null;
                              },
                            );
                          }

                          String? selectedCategoryId;
                          final categoryIds = categoriesController.categories
                              .map((c) => c['id'].toString())
                              .toList();
                          if (_categoryIdController.text.isNotEmpty &&
                              categoryIds.contains(_categoryIdController.text)) {
                            selectedCategoryId = _categoryIdController.text;
                          }

                          return DropdownButtonFormField<String>(
                            value: selectedCategoryId,
                            decoration: InputDecoration(
                              labelText: 'Category',
                              hintText: 'Select category',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                            dropdownColor: AppColors.surface,
                            iconEnabledColor: AppColors.primary,
                            style: AppTextStyles.bodyMedium
                                .copyWith(color: AppColors.textPrimary),
                            items: categoriesController.categories
                                .map<DropdownMenuItem<String>>((category) {
                              return DropdownMenuItem<String>(
                                value: category['id'].toString(),
                                child: Text(
                                  category['name'] ?? 'Unnamed Category',
                                  style: AppTextStyles.bodyMedium
                                      .copyWith(color: AppColors.textPrimary),
                                ),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              setState(() {
                                if (newValue != null) {
                                  _categoryIdController.text = newValue;
                                }
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                  return 'Category is required';
                              }
                              return null;
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _brandController,
                  decoration: InputDecoration(
                    labelText: 'Brand',
                    hintText: 'Enter brand name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.label),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _tagsController,
                  decoration: InputDecoration(
                    labelText: 'Tags',
                    hintText: 'Enter tags (comma separated)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _barcodeController,
                        decoration: InputDecoration(
                          labelText: 'Barcode',
                          hintText: 'Enter barcode',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _skuController,
                        decoration: InputDecoration(
                          labelText: 'SKU',
                          hintText: 'Enter SKU',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: controller.statusRequest == StatusRequest.loading
                      ? ElevatedButton(
                          onPressed: null,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            backgroundColor: AppColors.primary,
                          ),
                          child: const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                        )
                      : ElevatedButton(
                          onPressed: _updateProduct,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            backgroundColor: AppColors.primary,
                          ),
                          child: Text(
                            'Update Product',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
