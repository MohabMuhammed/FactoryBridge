import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'profile_data_store.dart';
import 'api/user_profile_api.dart';

class FactoryProductSetupScreen extends StatefulWidget {
  static const routeName = '/factory-product-setup';
  const FactoryProductSetupScreen({super.key});

  @override
  State<FactoryProductSetupScreen> createState() =>
      _FactoryProductSetupScreenState();
}

class _FactoryProductSetupScreenState extends State<FactoryProductSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late List<FactoryProductOption> _products;
  late String _factoryCategory;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final profile = UserProfileStore.instance.current;
    _factoryCategory = profile?.productCategories?.trim() ?? '';
    _products = profile?.factoryProducts.isNotEmpty == true
        ? profile!.factoryProducts
              .map(
                (item) => FactoryProductOption(
                  productName: item.productName,
                  unit: item.unit.isNotEmpty
                      ? item.unit
                      : _defaultUnitForCategory(_factoryCategory),
                  price: item.price,
                  minimumOrder: item.minimumOrder,
                  details: item.details,
                  availableColors: item.availableColors,
                  availableSizes: item.availableSizes,
                ),
              )
              .toList()
        : [
            FactoryProductOption(
              productName: '',
              unit: _defaultUnitForCategory(_factoryCategory),
              price: '',
            ),
          ];
  }

  List<String> get _unitOptions => _unitsForCategory(_factoryCategory);

  void _addProductRow() {
    setState(() {
      _products.add(
        FactoryProductOption(
          productName: '',
          unit: _defaultUnitForCategory(_factoryCategory),
          price: '',
        ),
      );
    });
  }

  void _removeProductRow(int index) {
    setState(() {
      _products.removeAt(index);
      if (_products.isEmpty) {
        _products.add(
          FactoryProductOption(
            productName: '',
            unit: _defaultUnitForCategory(_factoryCategory),
            price: '',
          ),
        );
      }
    });
  }

  Future<void> _saveProducts() async {
    final validProducts = _products
        .where((product) => product.isValid)
        .toList();
    if (validProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please add at least one product with a name and price.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isSaving = true);
      try {
        UserProfileStore.instance.updateFactoryProducts(validProducts);
        await UserProfileStore.instance.saveSession();
        
        // Sync to backend
        final token = UserProfileStore.instance.authToken;
        if (token != null) {
          final profile = UserProfileStore.instance.current;
          if (profile != null) {
            await UserProfileApi.saveOrUpdateProfile(profile, token);
          }
        }
        
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Production options saved successfully.'),
            backgroundColor: AppColors.buttonBlue,
          ),
        );
        Navigator.pop(context);
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to save product options. Try again.'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Production options'),
        elevation: 0,
        backgroundColor: AppColors.primaryBlue,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _factoryCategory.isNotEmpty
                    ? 'Category: $_factoryCategory'
                    : 'Describe your factory products',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add your products, materials or production options. Buyers will see what you manufacture and how you price each item.',
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView.separated(
                    itemCount: _products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final product = _products[index];
                      return Card(
                        key: ValueKey(product),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        color: Colors.white,
                        elevation: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Item ${index + 1}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  if (_products.length > 1)
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.redAccent,
                                      ),
                                      onPressed: () => _removeProductRow(index),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              _buildTextField(
                                label: 'Product / Material name',
                                initialValue: product.productName,
                                hint: _productNameHint(),
                                onChanged: (value) =>
                                    product.productName = value,
                                validator: (value) {
                                  if (value != null &&
                                      value.trim().isNotEmpty) {
                                    return null;
                                  }
                                  if (product.price.trim().isNotEmpty) {
                                    return 'Name is required for this item';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: _buildDropdownField(product),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    flex: 3,
                                    child: _buildTextField(
                                      label: 'Price',
                                      initialValue: product.price,
                                      hint: 'e.g. 25.00',
                                      keyboardType:
                                          TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      onChanged: (value) =>
                                          product.price = value,
                                      validator: (value) {
                                        if (value != null &&
                                            value.trim().isNotEmpty) {
                                          return null;
                                        }
                                        if (product.productName
                                            .trim()
                                            .isNotEmpty) {
                                          return 'Provide price for this item';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              if (_supportsColorField()) ...[
                                const SizedBox(height: 12),
                                _buildColorManager(product),
                              ],
                              if (_supportsSizeField()) ...[
                                const SizedBox(height: 12),
                                _buildSizeManager(product),
                              ],
                              const SizedBox(height: 12),
                              _buildTextField(
                                label: 'Notes / Details',
                                initialValue: product.details,
                                hint:
                                    'e.g. Available in white and black, Lead time 10 days',
                                maxLines: 2,
                                onChanged: (value) => product.details = value,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.buttonBlue,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: AppColors.buttonBlue.withOpacity(0.18),
                          ),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _addProductRow,
                      icon: const Icon(Icons.add, size: 20),
                      label: const Text('Add field'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProducts,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.buttonBlue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: AppColors.buttonBlue.withOpacity(0.18),
                      ),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    _isSaving ? 'Saving...' : 'Confirm product options',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String initialValue,
    required ValueChanged<String> onChanged,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      initialValue: initialValue,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: AppColors.lightBlue.withAlpha(100),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      onChanged: onChanged,
      validator: validator,
    );
  }

  Widget _buildDropdownField(FactoryProductOption product) {
    return DropdownButtonFormField<String>(
      value: product.unit.isNotEmpty
          ? product.unit
          : _defaultUnitForCategory(_factoryCategory),
      decoration: InputDecoration(
        labelText: 'Unit',
        filled: true,
        fillColor: AppColors.lightBlue.withAlpha(100),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      items: _unitOptions
          .map((unit) => DropdownMenuItem(value: unit, child: Text(unit)))
          .toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() => product.unit = value);
        }
      },
    );
  }

  Widget _buildColorManager(FactoryProductOption product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Available Colors / Finishes',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            if (product.availableColors.isNotEmpty)
              Text(
                '${product.availableColors.length}',
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (product.availableColors.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.lightBlue.withAlpha(80),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'No colors added yet. Add colors to offer variety to buyers.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.black54,
                fontStyle: FontStyle.italic,
              ),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...product.availableColors.map(
                (color) => Chip(
                  label: Text(color, style: const TextStyle(fontSize: 12)),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () {
                    setState(() {
                      product.availableColors.remove(color);
                    });
                  },
                  backgroundColor: AppColors.lightBlue.withAlpha(120),
                  side: BorderSide(
                    color: AppColors.buttonBlue.withOpacity(0.3),
                  ),
                ),
              ),
            ],
          ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              side: BorderSide(color: AppColors.buttonBlue.withOpacity(0.3)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => _showAddColorDialog(product),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add color'),
          ),
        ),
      ],
    );
  }

  void _showAddColorDialog(FactoryProductOption product) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Color / Finish'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: _colorHint(),
            filled: true,
            fillColor: AppColors.lightBlue.withAlpha(100),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final colorValue = controller.text.trim();
              if (colorValue.isNotEmpty) {
                setState(() {
                  if (!product.availableColors.contains(colorValue)) {
                    product.availableColors.add(colorValue);
                  }
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  List<String> _unitsForCategory(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('fabric')) {
      return ['per meter', 'per yard', 'per roll', 'per kg'];
    }
    if (lower.contains('footwear')) {
      return ['per pair', 'per piece', 'per set'];
    }
    if (lower.contains('bag')) {
      return ['per piece', 'per set', 'per batch'];
    }
    if (lower.contains('home')) {
      return ['per unit', 'per meter', 'per square meter'];
    }
    if (lower.contains('decor')) {
      return ['per piece', 'per set', 'per design'];
    }
    if (lower.contains('cosmetics')) {
      return ['per unit', 'per box', 'per batch'];
    }
    if (lower.contains('packaging')) {
      return ['per piece', 'per bundle', 'per lot'];
    }
    if (lower.contains('tools')) {
      return ['per piece', 'per set', 'per kit'];
    }
    if (lower.contains('equipment')) {
      return ['per set', 'per machine', 'per unit'];
    }
    return ['per unit', 'per piece', 'per set'];
  }

  Widget _buildSizeManager(FactoryProductOption product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Available Sizes',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            if (product.availableSizes.isNotEmpty)
              Text(
                '${product.availableSizes.length}',
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (product.availableSizes.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.lightBlue.withAlpha(80),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'No sizes added yet. Add sizes to specify options for buyers.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.black54,
                fontStyle: FontStyle.italic,
              ),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...product.availableSizes.map(
                (size) => Chip(
                  label: Text(size, style: const TextStyle(fontSize: 12)),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () {
                    setState(() {
                      product.availableSizes.remove(size);
                    });
                  },
                  backgroundColor: AppColors.lightBlue.withAlpha(120),
                  side: BorderSide(
                    color: AppColors.buttonBlue.withOpacity(0.3),
                  ),
                ),
              ),
            ],
          ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              side: BorderSide(color: AppColors.buttonBlue.withOpacity(0.3)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => _showAddSizeDialog(product),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add size'),
          ),
        ),
      ],
    );
  }

  void _showAddSizeDialog(FactoryProductOption product) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Size'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: _sizeHint(),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final size = controller.text.trim();
              if (size.isNotEmpty && !product.availableSizes.contains(size)) {
                setState(() {
                  product.availableSizes.add(size);
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  bool _supportsColorField() {
    final lower = _factoryCategory.toLowerCase();
    return lower.contains('fabric') ||
        lower.contains('bag') ||
        lower.contains('footwear') ||
        lower.contains('home') ||
        lower.contains('decor') ||
        lower.contains('cosmetics') ||
        lower.contains('packaging');
  }

  String _colorHint() {
    final lower = _factoryCategory.toLowerCase();
    if (lower.contains('fabric')) {
      return 'e.g. navy, ivory, printed floral';
    }
    if (lower.contains('bag')) {
      return 'e.g. black leather, tan, metallic finish';
    }
    if (lower.contains('footwear')) {
      return 'e.g. white, black, matte finish';
    }
    if (lower.contains('home')) {
      return 'e.g. beige, emerald, textured finish';
    }
    if (lower.contains('decor')) {
      return 'e.g. gold, rose gold, marble';
    }
    if (lower.contains('cosmetics')) {
      return 'e.g. matte black, glossy white, rose gold';
    }
    if (lower.contains('packaging')) {
      return 'e.g. kraft brown, glossy white, printed';
    }
    return 'e.g. navy, black, mixed colors';
  }

  String _productNameHint() {
    final lower = _factoryCategory.toLowerCase();
    if (lower.contains('fabric')) {
      return 'e.g. cotton canvas, denim, satin';
    }
    if (lower.contains('footwear')) {
      return 'e.g. sole rubber, shoe lining, lace material';
    }
    if (lower.contains('bag')) {
      return 'e.g. leather bag body, zipper, strap hardware';
    }
    if (lower.contains('home')) {
      return 'e.g. curtain fabric, sofa upholstery, table runner';
    }
    if (lower.contains('decor')) {
      return 'e.g. cushion cover, wall hanging, decorative trim';
    }
    if (lower.contains('cosmetics')) {
      return 'e.g. packaging box, label sticker, cream jar lid';
    }
    if (lower.contains('packaging')) {
      return 'e.g. carton box, bubble wrap, tape roll';
    }
    if (lower.contains('tools')) {
      return 'e.g. cutting mat, measuring tape, sewing awl';
    }
    if (lower.contains('equipment')) {
      return 'e.g. press machine, inspection tool, cutting equipment';
    }
    return 'e.g. Cotton fabric, zipper, foam sheet';
  }

  String _defaultUnitForCategory(String category) {
    final units = _unitsForCategory(category);
    return units.isNotEmpty ? units.first : 'per unit';
  }

  bool _supportsSizeField() {
    final lower = _factoryCategory.toLowerCase();
    return lower.contains('fabric') ||
        lower.contains('bag') ||
        lower.contains('footwear') ||
        lower.contains('garment') ||
        lower.contains('clothing') ||
        lower.contains('accessories');
  }

  String _sizeHint() {
    final lower = _factoryCategory.toLowerCase();
    if (lower.contains('fabric')) {
      return 'e.g. 44", 54", 60", 110", width';
    }
    if (lower.contains('footwear')) {
      return 'e.g. 5, 6, 7, 8, 9, 10, 11, 12';
    }
    if (lower.contains('bag') || lower.contains('garment') || lower.contains('clothing')) {
      return 'e.g. XS, S, M, L, XL, XXL or small, medium, large';
    }
    if (lower.contains('accessories')) {
      return 'e.g. one size, small, medium, large, custom';
    }
    return 'e.g. small, medium, large or custom dimensions';
  }
}
