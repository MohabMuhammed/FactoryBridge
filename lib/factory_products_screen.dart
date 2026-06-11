import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'constants/colors.dart';
import 'models/factory_listing_model.dart';
import 'api/factory_product_api.dart';
import 'profile_data_store.dart';
import 'api/sample_request_api.dart';

class FactoryProductsScreen extends StatefulWidget {
  static const routeName = '/factory-products';

  final String factoryId;
  final String factoryName;
  final List<FactoryProductOption> initialProducts;

  const FactoryProductsScreen({
    super.key,
    required this.factoryId,
    required this.factoryName,
    required this.initialProducts,
  });

  @override
  State<FactoryProductsScreen> createState() => _FactoryProductsScreenState();
}

class _FactoryProductsScreenState extends State<FactoryProductsScreen> {
  List<FactoryProductOption> _products = [];
  List<FactoryProductOption> _filtered = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();

  List<String> get _categories {
    final cats = <String>{'All'};
    for (final p in _products) {
      if (p.productName.isNotEmpty) cats.add(p.productName.split(' ').first);
    }
    return cats.toList();
  }

  @override
  void initState() {
    super.initState();
    _products = widget.initialProducts;
    _filtered = _products;
    _isLoading = _products.isEmpty;
    if (_products.isEmpty) _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final token = UserProfileStore.instance.authToken;
      final products = await FactoryProductApi.fetchFactoryProducts(
        widget.factoryId,
        token,
      );
      if (mounted) {
        setState(() {
          _products = products;
          _applyFilters();
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    setState(() {
      _filtered = _products.where((p) {
        final matchSearch = _searchQuery.isEmpty ||
            p.productName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            p.details.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchCat = _selectedCategory == 'All' ||
            p.productName.startsWith(_selectedCategory);
        return matchSearch && matchCat;
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroBanner(),
            _buildSearchBar(),
            _buildCategoryChips(),
            const SizedBox(height: 8),
            Expanded(child: _isLoading ? _buildShimmer() : _buildGrid()),
          ],
        ),
      ),
    );
  }

  // ── Hero banner (زي الـ security screen بالظبط) ──────────────────────────
  Widget _buildHeroBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Stack(
        children: [
          // الكارد الـ navy
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 22, 80, 22),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.factoryName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    color: AppColors.accentBeige,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Browse and request product samples\nfrom this factory.',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 13,
                    color: AppColors.accentBeige.withOpacity(0.75),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          // أيقونة يمين
          Positioned(
            right: 16,
            top: 0,
            bottom: 0,
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.accentBeige.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.factory_outlined,
                  color: AppColors.accentBeige,
                  size: 28,
                ),
              ),
            ),
          ),

          // زرار Back فوق الكارد
          Positioned(
            top: 12,
            left: 12,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.accentBeige.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: AppColors.accentBeige,
                  size: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Search bar ─────────────────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderGray),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (v) {
            _searchQuery = v;
            _applyFilters();
          },
          style: const TextStyle(
            fontFamily: 'Crimson',
            color: AppColors.primaryBlue,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: 'Search products...',
            hintStyle: const TextStyle(
              fontFamily: 'Crimson',
              color: AppColors.secondaryText,
              fontSize: 14,
            ),
            prefixIcon:
                const Icon(Icons.search, color: AppColors.secondaryText, size: 20),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close,
                        color: AppColors.secondaryText, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      _searchQuery = '';
                      _applyFilters();
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  // ── Category chips ─────────────────────────────────────────────────────────
  Widget _buildCategoryChips() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SizedBox(
        height: 38,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final cat = _categories[i];
            final isActive = _selectedCategory == cat;
            return GestureDetector(
              onTap: () {
                setState(() => _selectedCategory = cat);
                _applyFilters();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primaryBlue : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive
                        ? AppColors.primaryBlue
                        : AppColors.borderGray,
                  ),
                ),
                child: Text(
                  cat,
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: isActive
                        ? AppColors.accentBeige
                        : AppColors.primaryBlue,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── Grid ───────────────────────────────────────────────────────────────────
  Widget _buildGrid() {
    if (_filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inventory_2_outlined,
                size: 60, color: AppColors.borderGray),
            const SizedBox(height: 16),
            const Text(
              'No products found',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontSize: 16,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: GridView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.72,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: _filtered.length,
        itemBuilder: (context, index) =>
            _buildProductCard(_filtered[index]),
      ),
    );
  }

  // ── Product card ───────────────────────────────────────────────────────────
  Widget _buildProductCard(FactoryProductOption product) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderGray),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // صورة المنتج
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(16)),
            child: AspectRatio(
              aspectRatio: 1.1,
              child: product.imageUrl.isNotEmpty
                  ? Image.network(
                      product.imageUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: AppColors.lightBackground,
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryBlue,
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => _imagePlaceholder(),
                    )
                  : _imagePlaceholder(),
            ),
          ),

          // معلومات المنتج
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.productName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (product.price.isNotEmpty)
                    Text(
                      'Starts from ${product.price} / ${product.unit}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 12,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _onRequestSample(product),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(
                        Icons.science_outlined,
                        color: AppColors.accentBeige,
                        size: 14,
                      ),
                      label: const Text(
                        'Request Sample',
                        style: TextStyle(
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: AppColors.accentBeige,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: AppColors.lightBackground,
      child: const Center(
        child: Icon(
          Icons.inventory_2_outlined,
          color: AppColors.borderGray,
          size: 40,
        ),
      ),
    );
  }

  void _onRequestSample(FactoryProductOption product) {
    _showRequestSampleDialog(preselectedProduct: product);
  }

  // ── Request sample bottom sheet ────────────────────────────────────────────
  Future<void> _showRequestSampleDialog(
      {FactoryProductOption? preselectedProduct}) async {
    final notesController = TextEditingController();
    FactoryProductOption? selectedOption = preselectedProduct;
    String? selectedSize;
    String? selectedColor;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Request Sample',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<FactoryProductOption>(
                value: selectedOption,
                decoration: InputDecoration(
                  labelText: 'Choose product',
                  labelStyle:
                      const TextStyle(color: AppColors.primaryBlue),
                  filled: true,
                  fillColor: AppColors.lightBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.borderGray),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.borderGray),
                  ),
                ),
                items: _products
                    .map((p) => DropdownMenuItem(
                          value: p,
                          child: Text(
                            '${p.productName} • ${p.unit}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontFamily: 'Crimson',
                                color: AppColors.primaryBlue),
                          ),
                        ))
                    .toList(),
                onChanged: (value) => setModalState(() {
                  selectedOption = value;
                  selectedSize = null;
                  selectedColor = null;
                }),
              ),
              const SizedBox(height: 12),
              if (selectedOption != null &&
                  selectedOption!.availableSizes.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  value: selectedSize,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Select size',
                    labelStyle:
                        const TextStyle(color: AppColors.primaryBlue),
                    filled: true,
                    fillColor: AppColors.lightBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: AppColors.borderGray),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: AppColors.borderGray),
                    ),
                  ),
                  items: selectedOption!.availableSizes
                      .map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(s,
                                style: const TextStyle(
                                    fontFamily: 'Crimson')),
                          ))
                      .toList(),
                  onChanged: (v) =>
                      setModalState(() => selectedSize = v),
                ),
                const SizedBox(height: 12),
              ],
              if (selectedOption != null &&
                  selectedOption!.availableColors.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  value: selectedColor,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Select color / finish',
                    labelStyle:
                        const TextStyle(color: AppColors.primaryBlue),
                    filled: true,
                    fillColor: AppColors.lightBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: AppColors.borderGray),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: AppColors.borderGray),
                    ),
                  ),
                  items: selectedOption!.availableColors
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c,
                                style: const TextStyle(
                                    fontFamily: 'Crimson')),
                          ))
                      .toList(),
                  onChanged: (v) =>
                      setModalState(() => selectedColor = v),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: notesController,
                maxLines: 3,
                style: const TextStyle(
                    fontFamily: 'Crimson',
                    color: AppColors.primaryBlue),
                decoration: InputDecoration(
                  hintText: 'Additional notes (optional)',
                  hintStyle: const TextStyle(
                      fontFamily: 'Crimson',
                      color: AppColors.secondaryText),
                  filled: true,
                  fillColor: AppColors.lightBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.borderGray),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.borderGray),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.primaryBlue),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding:
                        const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                  ),
                  onPressed: selectedOption == null
                      ? null
                      : () async {
                          try {
                            final token =
                                UserProfileStore.instance.authToken ??
                                    '';
                            await SampleRequestApi.createRequest(
                              factoryId: widget.factoryId,
                              productName:
                                  selectedOption!.productName,
                              quantity: 1,
                              notes: notesController.text.trim(),
                              productOption: {
                                ...selectedOption!.toJson(),
                                if (selectedSize != null)
                                  'selectedSize': selectedSize,
                                if (selectedColor != null)
                                  'selectedColor': selectedColor,
                              },
                              token: token,
                            );
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content:
                                    Text('Sample request sent!'),
                                backgroundColor:
                                    AppColors.primaryBlue,
                              ),
                            );
                          } catch (_) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Failed to send request')),
                            );
                          }
                        },
                  child: const Text(
                    'Send Request',
                    style: TextStyle(
                      color: AppColors.accentBeige,
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Shimmer loading ────────────────────────────────────────────────────────
  Widget _buildShimmer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: GridView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.72,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => Shimmer.fromColors(
          baseColor: AppColors.borderGray,
          highlightColor: AppColors.lightBackground,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }
}