import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:typed_data';
import 'constants/colors.dart';
import 'profile_data_store.dart';
import 'api/user_profile_api.dart';
import 'brand_home.dart';
import 'factory_home.dart';
import 'package:file_picker/file_picker.dart';

class UserProfileForm extends StatefulWidget {
  static const routeName = '/user-profile-form';
  final String userType; // 'brand' or 'factory'

  const UserProfileForm({super.key, required this.userType});

  @override
  State<UserProfileForm> createState() => _UserProfileFormState();
}

class _UserProfileFormState extends State<UserProfileForm> {
  late final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Shared Fields
  final _businessNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  String? _selectedCategory;

  // Brand-specific Fields
  String? _selectedIndustry;
  final _contactInfoController = TextEditingController();
  File? _logoFile;
  Uint8List? _logoBytes; // ← For Web
  String? _logoFileName; // ← File name for display

  // Factory-specific Fields
  final _productionCapacityController = TextEditingController();
  final _certificationsController = TextEditingController();
  final _machineryController = TextEditingController();
  final List<File> _mediaFiles = [];
  List<Uint8List>? _mediaBytes; // ✅ Added here
  List<String>? _mediaFileNames;

  bool _isBrand = false;
  bool _isFactory = false;
  bool _isLoading = false;
  String? _errorMessage;

  static const List<String> _industryOptions = [
    'Fashion & Apparel',
    'Textile Manufacturing',
    'Bag & Accessories',
    'Footwear & Leather',
    'Home & Living',
    'Decor & Furnishings',
    'Printing & Packaging',
    'Cosmetics & Beauty',
    'Handmade & Craft',
    'Equipment & Machinery',
    'Sustainable Products',
    'Retail & Merchandising',
    'Sportswear & Activewear',
    'Luxury Goods',
    'Outdoor & Lifestyle',
  ];

  @override
  void initState() {
    super.initState();
    _isBrand = widget.userType == 'brand';
    _isFactory = widget.userType == 'factory';

    final profile = UserProfileStore.instance.current;
    if (profile != null) {
      _businessNameController.text =
          profile.businessName?.trim().isNotEmpty == true
          ? profile.businessName!
          : profile.username;
      _descriptionController.text = profile.description ?? '';
      _locationController.text = profile.location ?? '';
      _selectedCategory = kCategoryNames.contains(profile.productCategories)
          ? profile.productCategories
          : null;
      _selectedIndustry = _industryOptions.contains(profile.industry)
          ? profile.industry
          : null;
      _contactInfoController.text = profile.contactInfo ?? '';
      _productionCapacityController.text = profile.productionCapacity ?? '';
      _certificationsController.text = profile.certifications ?? '';
      _machineryController.text = profile.machinery ?? '';
    }
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _contactInfoController.dispose();
    _productionCapacityController.dispose();
    _certificationsController.dispose();
    _machineryController.dispose();
    super.dispose();
  }

  String get _homeRoute {
    return _isBrand ? BrandHomeScreen.routeName : FactoryHomeScreen.routeName;
  }

  void _ensureProfileExists() {
    UserProfileStore.instance.current ??= UserProfileData(
      userType: widget.userType,
      username: _businessNameController.text.trim().isNotEmpty
          ? _businessNameController.text.trim()
          : 'User',
      email: '',
    );
  }

  void _saveProfileData() {
    _ensureProfileExists();

    UserProfileStore.instance.updateCommonFields(
      businessName: _businessNameController.text.trim(),
      location: _locationController.text.trim(),
      description: _descriptionController.text.trim(),
      productCategories: _selectedCategory?.trim() ?? '',
    );

    if (_isBrand) {
      UserProfileStore.instance.updateBrandFields(
        industry: _selectedIndustry?.trim() ?? '',
        contactInfo: _contactInfoController.text.trim(),
      );
    } else {
      UserProfileStore.instance.updateFactoryFields(
        productionCapacity: _productionCapacityController.text.trim(),
        certifications: _certificationsController.text.trim(),
        machinery: _machineryController.text.trim(),
      );
    }
  }

  // ── Pick logo (brand) ──────────────────────────────────────────────────────
  Future<void> _pickLogo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true, // ← Important for Web to get bytes
    );
    if (result != null) {
      setState(() {
        _logoBytes = result.files.single.bytes;
        _logoFileName = result.files.single.name;
        // For Mobile only (not supported on Web)
        if (result.files.single.path != null) {
          _logoFile = File(result.files.single.path!);
        }
      });
    }
  }

  // ── Pick media files (factory) ─────────────────────────────────────────────
  Future<void> _pickMediaFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
      withData: true,
    );
    if (result != null) {
      setState(() {
        _mediaBytes = [];
        _mediaFileNames = [];
        _mediaFiles.clear();

        for (final file in result.files) {
          if (file.bytes != null) {
            _mediaBytes!.add(file.bytes!);
            _mediaFileNames!.add(file.name);
          } else if (file.path != null) {
            _mediaFiles.add(File(file.path!));
          }
        }
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final token = UserProfileStore.instance.authToken;
      if (token == null || token.isEmpty) {
        throw Exception('Authentication token missing. Please log in again.');
      }

      _saveProfileData();
      final profile = UserProfileStore.instance.current!;
      final savedProfile = await UserProfileApi.saveOrUpdateProfile(
        profile,
        token,
        logoFile: _logoFile,
        logoBytes: _logoBytes,
        logoFileName: _logoFileName,
        mediaFiles: _isFactory ? _mediaFiles : null,
        mediaBytes: _isFactory ? _mediaBytes : null,
        mediaFileNames: _isFactory ? _mediaFileNames : null,
      );
      UserProfileStore.instance.current = savedProfile;
      UserProfileStore.instance.updateMediaUrls(savedProfile.mediaUrls);
      await UserProfileStore.instance.saveSession();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_isBrand ? 'Brand' : 'Factory'} profile saved successfully!',
          ),
          backgroundColor: AppColors.buttonBlue,
        ),
      );

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, _homeRoute, (route) => false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to save profile. Please try again.';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage!),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSkipDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Skip Profile Setup?',
          style: TextStyle(
            color: AppColors.primaryBlue,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text(
          'You can complete your profile anytime to access all features and connect with more opportunities. Skipping now will limit some functionality.',
          style: TextStyle(color: AppColors.secondaryText, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Continue Setup',
              style: TextStyle(color: AppColors.buttonBlue),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              _saveProfileData();
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                _homeRoute,
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[400]),
            child: const Text('Skip', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildSharedFields() {
    return Column(
      children: [
        _buildTextFormField(
          controller: _businessNameController,
          label: _isBrand ? 'Brand Name' : 'Factory Name',
          hint: _isBrand ? 'Enter your brand name' : 'Enter your factory name',
          validator: (value) {
            if (value == null || value.isEmpty) return 'Name is required';
            if (value.length < 2) return 'Name must be at least 2 characters';
            return null;
          },
        ),
        const SizedBox(height: 20),
        _buildTextFormField(
          controller: _descriptionController,
          label: 'Description',
          hint: 'Describe your ${_isBrand ? 'brand' : 'factory'}',
          maxLines: 4,
          validator: (value) {
            if (value == null || value.isEmpty)
              return 'Description is required';
            if (value.length < 10)
              return 'Description must be at least 10 characters';
            return null;
          },
        ),
        const SizedBox(height: 20),
        _buildTextFormField(
          controller: _locationController,
          label: 'Location',
          hint: 'Enter your location',
          validator: (value) {
            if (value == null || value.isEmpty) return 'Location is required';
            return null;
          },
        ),
        const SizedBox(height: 20),
        _buildDropdownFormField(
          label: 'Product Category',
          value: _selectedCategory,
          hint: 'Select your category',
          items: kCategoryNames,
          onChanged: (value) => setState(() => _selectedCategory = value),
          validator: (value) {
            if (value == null || value.isEmpty)
              return 'Product category is required';
            return null;
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildBrandSpecificFields() {
    return Column(
      children: [
        _buildDropdownFormField(
          label: 'Industry',
          value: _selectedIndustry,
          hint: 'Select your industry',
          items: _industryOptions,
          onChanged: (value) => setState(() => _selectedIndustry = value),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Industry is required';
            return null;
          },
        ),
        const SizedBox(height: 20),
        _buildTextFormField(
          controller: _contactInfoController,
          label: 'Contact Information',
          hint: 'Phone, Email, Website, etc.',
          maxLines: 3,
          validator: (value) {
            if (value == null || value.isEmpty)
              return 'Contact information is required';
            return null;
          },
        ),
        const SizedBox(height: 20),

        // ── Logo Upload ──────────────────────────────────────────────────────
        _buildUploadSection(
          title: 'Upload Logo',
          subtitle:
              UserProfileStore.instance.current?.profileImageUrl?.isNotEmpty ==
                  true
              ? 'Your logo is already set'
              : 'Choose your brand logo',
          onTap: _pickLogo,
          fileName: _logoFileName ?? 'No file selected',
          actionText:
              (_logoFile != null ||
                  _logoBytes != null ||
                  UserProfileStore
                          .instance
                          .current
                          ?.profileImageUrl
                          ?.isNotEmpty ==
                      true)
              ? 'Tap to change'
              : 'Tap to upload',
          previewFile: _logoFile,
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildFactorySpecificFields() {
    return Column(
      children: [
        _buildTextFormField(
          controller: _productionCapacityController,
          label: 'Production Capacity',
          hint: 'E.g., 1000 units/month',
          validator: (value) {
            if (value == null || value.isEmpty)
              return 'Production capacity is required';
            return null;
          },
        ),
        const SizedBox(height: 20),
        _buildTextFormField(
          controller: _certificationsController,
          label: 'Certifications',
          hint: 'E.g., ISO 9001, ISO 14001, etc.',
          maxLines: 3,
          validator: (value) {
            if (value == null || value.isEmpty)
              return 'Please list any certifications';
            return null;
          },
        ),
        const SizedBox(height: 20),
        _buildTextFormField(
          controller: _machineryController,
          label: 'Machinery',
          hint: 'Describe your machinery and equipment',
          maxLines: 4,
          validator: (value) {
            if (value == null || value.isEmpty)
              return 'Please describe your machinery';
            return null;
          },
        ),
        const SizedBox(height: 20),

        // ── Media Upload ─────────────────────────────────────────────────────
        _buildUploadSection(
          title: 'Upload Photos/Videos',
          subtitle: 'Add factory images and videos',
          onTap: _pickMediaFiles,
          fileName:
              (_mediaBytes == null || _mediaBytes!.isEmpty) &&
                  _mediaFiles.isEmpty
              ? 'No files selected'
              : '${(_mediaBytes?.length ?? 0) + _mediaFiles.length} file(s) selected',
          actionText:
              (_mediaBytes != null && _mediaBytes!.isNotEmpty) ||
                  _mediaFiles.isNotEmpty ||
                  UserProfileStore.instance.current?.mediaUrls.isNotEmpty ==
                      true
              ? 'Tap to add more'
              : 'Tap to upload',
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildDropdownFormField({
    required String label,
    required String? value,
    required List<String> items,
    required String hint,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: items.contains(value) ? value : null,
          isExpanded: true,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFB0B0B0), fontSize: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.borderGray,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.buttonBlue,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
            ),
          ),
          validator: validator,
          onChanged: onChanged,
          items: items
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(
                    item,
                    style: const TextStyle(color: Colors.black87, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    required String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          minLines: maxLines == 1 ? 1 : maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFB0B0B0), fontSize: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.borderGray,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.buttonBlue,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(16),
          ),
          style: const TextStyle(color: Colors.black87, fontSize: 14),
        ),
      ],
    );
  }

  // ── Upload Section (logo preview + factory media) ──────────────────────────
  Widget _buildUploadSection({
    required String title,
    required String subtitle,
    required Future<void> Function() onTap,
    required String fileName,
    required String actionText,
    File? previewFile,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          // ✅
          onTap: () async => await onTap(),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderGray, width: 2),
              borderRadius: BorderRadius.circular(12),
              color: AppColors.lightBackground,
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // ── Logo preview ─────────────────────────────────────────────
                if (_logoBytes != null) ...[
                  // Web: display from bytes
                  ClipRRect(
                    borderRadius: BorderRadius.circular(60),
                    child: Image.memory(
                      _logoBytes!,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap to change',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 11,
                    ),
                  ),
                ] else if (previewFile != null) ...[
                  // Mobile: display from File
                  ClipRRect(
                    borderRadius: BorderRadius.circular(60),
                    child: Image.file(
                      previewFile,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap to change',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 11,
                    ),
                  ),
                ] else ...[
                  Icon(
                    _isBrand ? Icons.image : Icons.videocam,
                    color: AppColors.buttonBlue,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.buttonBlue,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    actionText,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  fileName,
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
        title: Text(
          '${_isBrand ? 'Brand' : 'Factory'} Profile',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _showSkipDialog,
            child: const Text(
              'Skip',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Container(
        color: AppColors.lightBackground,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.lightBackground,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isBrand
                              ? '🏷️ Brand Information'
                              : '🏭 Factory Information',
                          style: const TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isBrand
                              ? 'Fill in your brand details'
                              : 'Fill in your factory details',
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  if (_errorMessage != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.redAccent),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  _buildSharedFields(),
                  if (_isBrand) _buildBrandSpecificFields(),
                  if (_isFactory) _buildFactorySpecificFields(),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text(
                              'Complete Profile',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
