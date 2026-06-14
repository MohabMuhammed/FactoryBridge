import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'constants/colors.dart';
import 'profile_data_store.dart';
import 'api/user_profile_api.dart';
import 'dart:typed_data';
import 'services/safe_state_mixin.dart';

class FactoryProductSetupScreen extends StatefulWidget {
  static const routeName = '/factory-product-setup';
  const FactoryProductSetupScreen({super.key});

  @override
  State<FactoryProductSetupScreen> createState() =>
      _FactoryProductSetupScreenState();
}

class _FactoryProductSetupScreenState extends State<FactoryProductSetupScreen>
    with SafeStateMixin {
  final _formKey = GlobalKey<FormState>();
  late List<FactoryProductOption> _products;
  late String _factoryCategory;
  bool _isSaving = false;

  // selected media files to upload
  final List<File> _selectedMediaFiles = [];
  // already-uploaded URLs from backend (shown in profile)
  List<String> _existingMediaUrls = [];
  final List<Uint8List?> _productImageFiles = [];

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    final profile = UserProfileStore.instance.current;
    _factoryCategory = profile?.productCategories?.trim() ?? '';

    // Load existing media URLs from store
    _existingMediaUrls = List.from(profile?.mediaUrls ?? []);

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
                  imageUrl: item.imageUrl, // ← أضيفي السطر ده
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
    _productImageFiles.addAll(
      List.filled(_products.length, null),
    ); // ← هنا
  }

  List<String> get _unitOptions => _unitsForCategory(_factoryCategory);

  // ── Media Picker ────────────────────────────────────────────────────────────
  Future<void> _pickMedia() async {
    final picked = await _picker.pickMultiImage(imageQuality: 80);
    if (picked.isEmpty) return;
    safeSetState(() {
      for (final xfile in picked) {
        _selectedMediaFiles.add(File(xfile.path));
      }
    });
  }

  Future<void> _pickFromCamera() async {
    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );
    if (picked == null) return;
    safeSetState(() => _selectedMediaFiles.add(File(picked.path)));
  }

  void _removeNewFile(int index) {
    safeSetState(() => _selectedMediaFiles.removeAt(index));
  }

  void _removeExistingUrl(int index) {
    safeSetState(() => _existingMediaUrls.removeAt(index));
  }

  // ── Product rows ────────────────────────────────────────────────────────────
  void _addProductRow() {
    safeSetState(() {
      _products.add(
        FactoryProductOption(
          productName: '',
          unit: _defaultUnitForCategory(_factoryCategory),
          price: '',
        ),
      );
      _productImageFiles.add(null); // ← هنا
    });
  }

  void _removeProductRow(int index) {
    safeSetState(() {
      _products.removeAt(index);
      _productImageFiles.removeAt(index); // ← محتاجة تضيفيها هنا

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

  // ── Save ─────────────────────────────────────────────────────────────────────
  Future<void> _saveProducts() async {
    final validProducts = _products.where((p) => p.isValid).toList();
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

    if (!(_formKey.currentState?.validate() ?? false)) return;

    safeSetState(() => _isSaving = true);
    try {
      UserProfileStore.instance.updateFactoryProducts(validProducts);
      await UserProfileStore.instance.saveSession();

      final token = UserProfileStore.instance.authToken;
      final profile = UserProfileStore.instance.current;

      if (token != null && profile != null) {
        // ✅ We send:
        //    - new files (mediaFiles)
        //    - existing URLs the user didn't delete (existingMediaUrls)
        //    so the backend can merge both
        final updatedProfile = await UserProfileApi.saveOrUpdateProfile(
          profile,
          token,
          mediaFiles: _selectedMediaFiles.isNotEmpty
              ? _selectedMediaFiles
              : null,
          existingMediaUrls: _existingMediaUrls,
          productImageBytes: _productImageFiles,
        );

        // ✅ Update the store with the new URLs returned from the backend

        UserProfileStore.instance.updateMediaUrls(updatedProfile.mediaUrls);
        if (updatedProfile.factoryProducts.isNotEmpty) {
          UserProfileStore.instance.updateFactoryProducts(
            updatedProfile.factoryProducts,
          );
        }
        await UserProfileStore.instance.saveSession();

        safeSetState(() {
          _existingMediaUrls = List.from(updatedProfile.mediaUrls);
          _selectedMediaFiles.clear();
        });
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
            content: Text('Unable to save. Try again.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) safeSetState(() => _isSaving = false);
    }
  }

  // ── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Production options'),
        elevation: 0,
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.accentBeige,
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
              const Text(
                'Add your products, materials or production options. Buyers will see what you manufacture and how you price each item.',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      // ── Factory Photos/Videos Section ──────────────────────
                      _buildMediaSection(),
                      const SizedBox(height: 20),
                      // ── Products ───────────────────────────────────────────
                      ...List.generate(_products.length, (index) {
                        final product = _products[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Card(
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
                                          onPressed: () =>
                                              _removeProductRow(index),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  _buildTextField(
                                    label: 'Product / Material name',
                                    initialValue: product.productName,
                                    hint: _productNameHint(),
                                    onChanged: (v) => product.productName = v,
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
                                  _buildProductImagePicker(
                                    index,
                                  ), // ← هنا
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: _buildDropdownField(product),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        flex: 2,
                                        child: _buildTextField(
                                          label: 'Price',
                                          initialValue: product.price,
                                          hint: 'e.g. 25.00',
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          onChanged: (v) => product.price = v,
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
                                    onChanged: (v) => product.details = v,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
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
                            color: AppColors.buttonBlue.withValues(alpha: 0.18),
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
                    backgroundColor: AppColors.buttonBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Complete Profile'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Media Section Widget ──────────────────────────────────────────────────
  Widget _buildMediaSection() {
    final hasAny =
        _existingMediaUrls.isNotEmpty || _selectedMediaFiles.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Factory Photos / Videos',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),

        // ── Existing uploaded photos (from backend) ──
        if (_existingMediaUrls.isNotEmpty) ...[
          SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _existingMediaUrls.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        _existingMediaUrls[i],
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 100,
                          height: 100,
                          color: Colors.grey.shade200,
                          child: const Icon(
                            Icons.broken_image,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _removeExistingUrl(i),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(2),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 8),
        ],

        // ── Newly selected files (not yet uploaded) ──
        if (_selectedMediaFiles.isNotEmpty) ...[
          SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _selectedMediaFiles.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        _selectedMediaFiles[i],
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _removeNewFile(i),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(2),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                    // "new" badge
                    Positioned(
                      bottom: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.buttonBlue.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'New',
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 8),
        ],

        // ── Upload button ──
        GestureDetector(
          onTap: () => _showMediaPickerSheet(),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: AppColors.lightBackground.withAlpha(80),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.buttonBlue.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  hasAny
                      ? Icons.add_photo_alternate_outlined
                      : Icons.videocam_outlined,
                  color: AppColors.buttonBlue,
                  size: 32,
                ),
                const SizedBox(height: 6),
                Text(
                  hasAny
                      ? 'Add more photos / videos'
                      : 'Add factory images and videos',
                  style: TextStyle(
                    color: AppColors.buttonBlue,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Tap to upload',
                  style: TextStyle(color: Colors.black45, fontSize: 12),
                ),
                if (!hasAny)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      'No files selected',
                      style: TextStyle(color: Colors.green, fontSize: 11),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showMediaPickerSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickMedia();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickFromCamera();
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────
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
        fillColor: AppColors.lightBackground.withAlpha(100),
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
      initialValue: product.unit.isNotEmpty
          ? product.unit
          : _defaultUnitForCategory(_factoryCategory),
      decoration: InputDecoration(
        labelText: 'Unit',
        filled: true,
        fillColor: AppColors.lightBackground.withAlpha(100),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      items: _unitOptions
          .map((u) => DropdownMenuItem(value: u, child: Text(u)))
          .toList(),
      onChanged: (value) {
        if (value != null) safeSetState(() => product.unit = value);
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
              color: AppColors.lightBackground.withAlpha(80),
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
            children: product.availableColors
                .map(
                  (color) => Chip(
                    label: Text(color, style: const TextStyle(fontSize: 12)),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () => safeSetState(
                      () => product.availableColors.remove(color),
                    ),
                    backgroundColor: AppColors.lightBackground.withAlpha(120),
                    side: BorderSide(
                      color: AppColors.buttonBlue.withValues(alpha: 0.3),
                    ),
                  ),
                )
                .toList(),
          ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              side: BorderSide(
                color: AppColors.buttonBlue.withValues(alpha: 0.3),
              ),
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
            fillColor: AppColors.lightBackground.withAlpha(100),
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
              final v = controller.text.trim();
              if (v.isNotEmpty && !product.availableColors.contains(v)) {
                safeSetState(() => product.availableColors.add(v));
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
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
              color: AppColors.lightBackground.withAlpha(80),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'No sizes added yet.',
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
            children: product.availableSizes
                .map(
                  (size) => Chip(
                    label: Text(size, style: const TextStyle(fontSize: 12)),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () =>
                        safeSetState(() => product.availableSizes.remove(size)),
                    backgroundColor: AppColors.lightBackground.withAlpha(120),
                    side: BorderSide(
                      color: AppColors.buttonBlue.withValues(alpha: 0.3),
                    ),
                  ),
                )
                .toList(),
          ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              side: BorderSide(
                color: AppColors.buttonBlue.withValues(alpha: 0.3),
              ),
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
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
              final s = controller.text.trim();
              if (s.isNotEmpty && !product.availableSizes.contains(s)) {
                safeSetState(() => product.availableSizes.add(s));
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImagePicker(int index) {
    final Uint8List? file = index < _productImageFiles.length
        ? _productImageFiles[index]
        : null;
    final existingUrl = _products[index].imageUrl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Product Image',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final picked = await _picker.pickImage(
              source: ImageSource.gallery,
              imageQuality: 80,
            );
            if (picked == null) return;
            final bytes = await picked.readAsBytes();
            safeSetState(() => _productImageFiles[index] = bytes);
          },
          child: Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.lightBackground.withAlpha(80),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.buttonBlue.withValues(alpha: 0.2),
              ),
            ),
            child: file != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.memory(file, fit: BoxFit.cover),
                  )
                : existingUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(existingUrl, fit: BoxFit.cover),
                  )
                : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 32,
                        color: Colors.black45,
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Add product image',
                        style: TextStyle(color: Colors.black45, fontSize: 13),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  // ── Category helpers (unchanged) ─────────────────────────────────────────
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
    if (lower.contains('printing') || lower.contains('print')) {
      return ['per sheet', 'per roll', 'per pack', 'per box'];
    }
    if (lower.contains('garment')) {
      return ['per piece', 'per set', 'per pack'];
    }
    if (lower.contains('home')) {
      return ['per unit', 'per meter', 'per square meter', 'per piece'];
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
    if (lower.contains('handmade')) {
      return ['per piece', 'per set', 'per batch'];
    }
    if (lower.contains('tools')) {
      return ['per piece', 'per set', 'per kit'];
    }
    if (lower.contains('equip')) {
      return ['per set', 'per machine', 'per unit'];
    }
    return ['per unit', 'per piece', 'per set'];
  }

  String _defaultUnitForCategory(String category) {
    final units = _unitsForCategory(category);
    return units.isNotEmpty ? units.first : 'per unit';
  }

  bool _supportsColorField() {
    final lower = _factoryCategory.toLowerCase();
    return lower.contains('fabric') ||
        lower.contains('bag') ||
        lower.contains('footwear') ||
        lower.contains('home') ||
        lower.contains('decor') ||
        lower.contains('cosmetics') ||
        lower.contains('packaging') ||
        lower.contains('printing') ||
        lower.contains('garment') ||
        lower.contains('handmade');
  }

  bool _supportsSizeField() {
    final lower = _factoryCategory.toLowerCase();
    return lower.contains('fabric') ||
        lower.contains('bag') ||
        lower.contains('footwear') ||
        lower.contains('garment') ||
        lower.contains('clothing') ||
        lower.contains('accessories') ||
        lower.contains('printing') ||
        lower.contains('home') ||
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
    if (lower.contains('printing')) {
      return 'e.g. CMYK, spot color, glossy, matte';
    }
    if (lower.contains('garment')) {
      return 'e.g. denim blue, black, embroidered finish';
    }
    if (lower.contains('handmade')) {
      return 'e.g. natural, painted, distressed finish';
    }
    return 'e.g. navy, black, mixed colors';
  }

  String _productNameHint() {
    final lower = _factoryCategory.toLowerCase();
    if (lower.contains('fabric')) {
      return 'e.g. cotton canvas, denim, satin';
    }
    if (lower.contains('footwear')) {
      return 'e.g. sole rubber, shoe lining';
    }
    if (lower.contains('bag')) {
      return 'e.g. leather bag body, zipper, strap hardware';
    }
    if (lower.contains('printing')) {
      return 'e.g. paper stock, ink cartridge, printing plate';
    }
    if (lower.contains('home')) {
      return 'e.g. curtain fabric, sofa upholstery';
    }
    if (lower.contains('decor')) {
      return 'e.g. cushion cover, wall hanging';
    }
    if (lower.contains('cosmetics')) {
      return 'e.g. packaging box, label sticker';
    }
    if (lower.contains('packaging')) {
      return 'e.g. carton box, bubble wrap';
    }
    if (lower.contains('garment')) {
      return 'e.g. buttons, zippers, trim';
    }
    if (lower.contains('handmade')) {
      return 'e.g. hand-poured candle, macrame wall hanging';
    }
    if (lower.contains('tools')) {
      return 'e.g. cutting mat, measuring tape';
    }
    if (lower.contains('equip')) {
      return 'e.g. press machine, cutting equipment';
    }
    return 'e.g. Cotton fabric, zipper, foam sheet';
  }

  String _sizeHint() {
    final lower = _factoryCategory.toLowerCase();
    if (lower.contains('fabric')) {
      return 'e.g. 44", 54", 60", 110", width';
    }
    if (lower.contains('footwear')) {
      return 'e.g. 5, 6, 7, 8, 9, 10';
    }
    if (lower.contains('bag') ||
        lower.contains('garment') ||
        lower.contains('clothing')) {
      return 'e.g. XS, S, M, L, XL, XXL';
    }
    if (lower.contains('accessories')) {
      return 'e.g. one size, small, medium, large';
    }
    if (lower.contains('printing')) {
      return 'e.g. A4, A3, custom sheet size';
    }
    if (lower.contains('home')) {
      return 'e.g. 2m x 3m, 120cm x 180cm, custom dimensions';
    }
    if (lower.contains('packaging')) {
      return 'e.g. 30x30 cm, 12"x12", custom box size';
    }
    return 'e.g. small, medium, large or custom dimensions';
  }
}
