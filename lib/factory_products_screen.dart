import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'constants/colors.dart';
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
        final matchSearch =
            _searchQuery.isEmpty ||
            p.productName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            p.details.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchCat =
            _selectedCategory == 'All' ||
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.navyBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.arrow_back,
                color: AppColors.navyBlue,
                size: 18,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Stack(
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
            ],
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
          border: Border.all(color: AppColors.borderGray.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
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
            prefixIcon: const Icon(
              Icons.search,
              color: AppColors.secondaryText,
              size: 20,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.secondaryText,
                      size: 18,
                    ),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primaryBlue
                      : AppColors.lightBackground,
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
            Icon(
              Icons.inventory_2_outlined,
              size: 60,
              color: AppColors.borderGray,
            ),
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
          childAspectRatio: 0.62,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: _filtered.length,
        itemBuilder: (context, index) => _buildProductCard(_filtered[index]),
      ),
    );
  }

  // ── Product card ───────────────────────────────────────────────────────────
  Widget _buildProductCard(FactoryProductOption product) {
    return GestureDetector(
      onTap: () => _showProductDetail(product),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderGray.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // صورة المنتج
            GestureDetector(
              onTap: product.imageUrl.isNotEmpty
                  ? () =>
                        _openImageViewer(product.imageUrl, product.productName)
                  : null,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: AspectRatio(
                  aspectRatio: 1.1,
                  child: product.imageUrl.isNotEmpty
                      ? Hero(
                          tag: 'product-img-${product.productName}',
                          child: Image.network(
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
                          ),
                        )
                      : _imagePlaceholder(),
                ),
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
                      height: 36,
                      child: ElevatedButton(
                        onPressed: () => _onRequestSample(product),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 10,
                          ),
                          minimumSize: const Size.fromHeight(34),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.science_outlined,
                              color: AppColors.accentBeige,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Request Sample',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'Crimson',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  color: AppColors.accentBeige,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ), // Container
    ); // GestureDetector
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

  void _showProductDetail(FactoryProductOption product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scrollController) => Container(
          decoration: const BoxDecoration(
            color: AppColors.lightBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderGray,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                product.productName,
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  color: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(height: 16),
              
              if (product.imageUrl.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    _openImageViewer(product.imageUrl, product.productName);
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 2.0,
                      child: Hero(
                        tag: 'product-img-\${product.productName}',
                        child: Image.network(
                          product.imageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (_, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              color: AppColors.borderGray.withOpacity(0.3),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primaryBlue,
                                  strokeWidth: 2,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _detailTile(
                      label: 'Unit',
                      value: product.unit,
                      icon: Icons.straighten_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _detailTile(
                      label: 'Price',
                      value: product.price.isNotEmpty
                          ? '${product.price} EGP'
                          : '—',
                      icon: Icons.payments_outlined,
                    ),
                  ),
                ],
              ),
              if (product.availableColors.isNotEmpty) ...[
                const SizedBox(height: 16),
                _sectionLabel(
                  'Available Colors / Finishes',
                  product.availableColors.length,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: product.availableColors
                      .map((c) => _chip(c))
                      .toList(),
                ),
              ],
              if (product.availableSizes.isNotEmpty) ...[
                const SizedBox(height: 16),
                _sectionLabel('Available Sizes', product.availableSizes.length),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: product.availableSizes
                      .map((s) => _chip(s))
                      .toList(),
                ),
              ],
              if (product.details.isNotEmpty) ...[
                const SizedBox(height: 16),
                _sectionLabel('Notes / Details', null),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.borderGray.withOpacity(0.5),
                    ),
                  ),
                  child: Text(
                    product.details,
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 14,
                      color: AppColors.primaryBlue,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showRequestSampleDialog(preselectedProduct: product);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(
                    Icons.science_outlined,
                    color: AppColors.accentBeige,
                    size: 16,
                  ),
                  label: const Text(
                    'Request Sample',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppColors.accentBeige,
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

  Widget _detailTile({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderGray.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryBlue, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 11,
                    color: AppColors.secondaryText,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String title, int? count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Crimson',
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: AppColors.primaryBlue,
          ),
        ),
        if (count != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: AppColors.primaryBlue,
              ),
            ),
          ),
      ],
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderGray.withOpacity(0.6)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Crimson',
          fontSize: 13,
          color: AppColors.primaryBlue,
        ),
      ),
    );
  }

  void _openImageViewer(String imageUrl, String productName) {
    Navigator.push(
      context,
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black87,
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: _ImageViewerPage(
            imageUrl: imageUrl,
            heroTag: 'product-img-$productName',
            productName: productName,
          ),
        ),
      ),
    );
  }

  void _onRequestSample(FactoryProductOption product) {
    _showRequestSampleDialog(preselectedProduct: product);
  }

  // ── Request sample bottom sheet ────────────────────────────────────────────
Future<void> _showRequestSampleDialog({
  FactoryProductOption? preselectedProduct,
}) async {
  final notesController = TextEditingController();
  int sampleQuantity = 1;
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
      builder: (context, setModalState) => SingleChildScrollView(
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
            // Quantity selector
            Row(
              children: [
                const Text(
                  'Number of samples',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 15,
                    color: AppColors.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.lightBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderGray),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove, size: 18),
                        color: AppColors.primaryBlue,
                        onPressed: () => setModalState(() {
                          if (sampleQuantity > 1) sampleQuantity--;
                        }),
                      ),
                      Text(
                        '$sampleQuantity',
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add, size: 18),
                        color: AppColors.primaryBlue,
                        onPressed: () => setModalState(() {
                          if (sampleQuantity < 10) sampleQuantity++;
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Size dropdown
            if (preselectedProduct != null &&
                preselectedProduct.availableSizes.isNotEmpty) ...[
              DropdownButtonFormField<String>(
                value: selectedSize,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Select size',
                  labelStyle: const TextStyle(color: AppColors.primaryBlue),
                  filled: true,
                  fillColor: AppColors.lightBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.borderGray),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.borderGray),
                  ),
                ),
                items: preselectedProduct.availableSizes
                    .map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s, style: const TextStyle(fontFamily: 'Crimson')),
                        ))
                    .toList(),
                onChanged: (v) => setModalState(() => selectedSize = v),
              ),
              const SizedBox(height: 12),
            ],
            // Color dropdown
            if (preselectedProduct != null &&
                preselectedProduct.availableColors.isNotEmpty) ...[
              DropdownButtonFormField<String>(
                value: selectedColor,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Select color / finish',
                  labelStyle: const TextStyle(color: AppColors.primaryBlue),
                  filled: true,
                  fillColor: AppColors.lightBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.borderGray),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.borderGray),
                  ),
                ),
                items: preselectedProduct.availableColors
                    .map((c) => DropdownMenuItem(
                          value: c,
                          child: Text(c, style: const TextStyle(fontFamily: 'Crimson')),
                        ))
                    .toList(),
                onChanged: (v) => setModalState(() => selectedColor = v),
              ),
              const SizedBox(height: 12),
            ],
            // Notes
            TextField(
              controller: notesController,
              maxLines: 3,
              style: const TextStyle(
                fontFamily: 'Crimson',
                color: AppColors.primaryBlue,
              ),
              decoration: InputDecoration(
                hintText: 'Additional notes (optional)',
                hintStyle: const TextStyle(
                  fontFamily: 'Crimson',
                  color: AppColors.secondaryText,
                ),
                filled: true,
                fillColor: AppColors.lightBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderGray),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderGray),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primaryBlue),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Order Summary
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.lightBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderGray),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.receipt_long_outlined,
                          size: 16, color: AppColors.primaryBlue),
                      SizedBox(width: 6),
                      Text(
                        'Order Summary',
                        style: TextStyle(
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  _summaryRow('Product', preselectedProduct?.productName ?? '—'),
                  const SizedBox(height: 6),
                  _summaryRow(
                    'Unit Price',
                    preselectedProduct?.price.isNotEmpty == true
                        ? 'EGP ${preselectedProduct!.price} / ${preselectedProduct.unit}'
                        : '—',
                  ),
                  const SizedBox(height: 6),
                  _summaryRow('Quantity', '$sampleQuantity samples'),
                  if (selectedSize != null) ...[
                    const SizedBox(height: 6),
                    _summaryRow('Size', selectedSize!),
                  ],
                  if (selectedColor != null) ...[
                    const SizedBox(height: 6),
                    _summaryRow('Color / Finish', selectedColor!),
                  ],
                  const SizedBox(height: 6),
                  const Divider(height: 1),
                  const SizedBox(height: 6),
                  _summaryRow(
                    'Total',
                    preselectedProduct?.price.isNotEmpty == true
                        ? 'EGP ${(double.tryParse(preselectedProduct!.price) ?? 0) * sampleQuantity}'
                        : '—',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                ),
                onPressed: () async {
                  try {
                    final token = UserProfileStore.instance.authToken ?? '';
                    await SampleRequestApi.createRequest(
                  factoryId: widget.factoryId,
  productName: preselectedProduct?.productName ?? '',
  quantity: sampleQuantity,
  notes: notesController.text.trim(),
  
  productOption: {
    ...?preselectedProduct?.toJson(),
    if (selectedSize != null) 'selectedSize': selectedSize,
    if (selectedColor != null) 'selectedColor': selectedColor,
    'totalPrice': (double.tryParse(preselectedProduct?.price ?? '') ?? 0) * sampleQuantity,
  },
  token: token,
);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Sample request sent!'),
                        backgroundColor: AppColors.primaryBlue,
                      ),
                    );
                  } catch (_) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Failed to send request')),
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
Widget _summaryRow(String label, String value) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontFamily: 'Crimson',
          fontSize: 13,
          color: AppColors.secondaryText,
        ),
      ),
      Text(
        value,
        style: const TextStyle(
          fontFamily: 'Crimson',
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: AppColors.primaryBlue,
        ),
      ),
    ],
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

// ── Full-screen image viewer ─────────────────────────────────────────────────
class _ImageViewerPage extends StatelessWidget {
  final String imageUrl;
  final String heroTag;
  final String productName;

  const _ImageViewerPage({
    required this.imageUrl,
    required this.heroTag,
    required this.productName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // خلفية سوداء شفافة — دوس عليها للرجوع
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(color: Colors.black87),
          ),

          // الصورة في المنتصف
          Center(
            child: Hero(
              tag: heroTag,
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    loadingBuilder: (_, child, progress) {
                      if (progress == null) return child;
                      return const SizedBox(
                        width: 60,
                        height: 60,
                        child: CircularProgressIndicator(
                          color: AppColors.accentBeige,
                          strokeWidth: 2,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          // اسم المنتج فوق + زرار X
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        productName,
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
