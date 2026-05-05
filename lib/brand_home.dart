import 'package:flutter/material.dart';
import 'constants/colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
// DATA MODELS
// ─────────────────────────────────────────────────────────────────────────────

class FactoryCardModel {
  final String factoryName;
  final String description;
  final double rating;
  final bool isBestSeller;
  bool isFavorite;

  FactoryCardModel({
    required this.factoryName,
    required this.description,
    required this.rating,
    this.isBestSeller = false,
    this.isFavorite = false,
  });
}

class SupplierProductModel {
  final String name;
  final String subtitle;
  final double rating;
  final int reviewCount;
  final String country;
  final String countryFlag;
  final bool isVerified;
  final bool isReadyStock;
  final bool isEcoFriendly;
  final String manufacturerYears;
  final int imageCount;
  final bool isBestSeller;
  bool isFavorite;

  SupplierProductModel({
    required this.name,
    required this.subtitle,
    required this.rating,
    required this.reviewCount,
    required this.country,
    required this.countryFlag,
    required this.isVerified,
    required this.isReadyStock,
    required this.isEcoFriendly,
    required this.manufacturerYears,
    required this.imageCount,
    this.isBestSeller = false,
    this.isFavorite = false,
  });
}

class CategoryItem {
  final String name;
  // TODO: replace with imageUrl String from backend API
  final Color placeholderColor;
  const CategoryItem({required this.name, required this.placeholderColor});
}

// ─────────────────────────────────────────────────────────────────────────────
// BRAND HOME SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class BrandHomeScreen extends StatefulWidget {
  static const routeName = '/brand-home';
  const BrandHomeScreen({super.key});

  @override
  State<BrandHomeScreen> createState() => _BrandHomeScreenState();
}

class _BrandHomeScreenState extends State<BrandHomeScreen> {
  int _selectedNavIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  // ── Categories
  // TODO: replace placeholderColor with Image.network(cat.imageUrl) from backend
  final List<CategoryItem> _categories = const [
    CategoryItem(name: 'Fabric materials',    placeholderColor: Color(0xFF4A90C4)),
    CategoryItem(name: 'Garment Accessories', placeholderColor: Color(0xFF4A4A4A)),
    CategoryItem(name: 'Footwear Mat...',      placeholderColor: Color(0xFF6B8CBA)),
    CategoryItem(name: 'Bag Materials',        placeholderColor: Color(0xFFB87333)),
    CategoryItem(name: 'Printing',             placeholderColor: Color(0xFF7CB87F)),
    CategoryItem(name: 'Home Material',        placeholderColor: Color(0xFF8B7355)),
    CategoryItem(name: 'Decor Materials',      placeholderColor: Color(0xFF6B9080)),
    CategoryItem(name: 'Food Ingredients',     placeholderColor: Color(0xFFD4615A)),
    CategoryItem(name: 'Beauty',               placeholderColor: Color(0xFFE8A0BF)),
  ];

  // ── TODO: replace with GET /factories/recommended ──
  final List<FactoryCardModel> _recommendedFactories = [
    FactoryCardModel(factoryName: 'FactoryName', description: 'Description Description Description Description Description Description Description', rating: 4.1, isBestSeller: true),
    FactoryCardModel(factoryName: 'FactoryName', description: 'Description Description Description Description Description Description Description', rating: 4.1),
    FactoryCardModel(factoryName: 'FactoryName', description: 'Description Description Description Description Description Description Description', rating: 4.1),
  ];

  // ── TODO: replace with GET /factories/top-deals ──
  final List<FactoryCardModel> _topDeals = [
    FactoryCardModel(factoryName: 'FactoryName', description: 'Description Description Description Description Description Description Description', rating: 4.1, isBestSeller: true),
    FactoryCardModel(factoryName: 'FactoryName', description: 'Description Description Description Description Description Description Description', rating: 4.1),
    FactoryCardModel(factoryName: 'FactoryName', description: 'Description Description Description Description Description Description Description', rating: 4.1),
  ];

  // ── TODO: replace with GET /suppliers/listings ──
  final List<SupplierProductModel> _supplierProducts = [
    SupplierProductModel(name: 'Linen Blend Fabric', subtitle: 'Soft•Breathable•Summer Wear', rating: 4.6, reviewCount: 135, country: 'Italy', countryFlag: '🇮🇹', isVerified: true, isReadyStock: true, isEcoFriendly: true, manufacturerYears: '8+', imageCount: 12, isBestSeller: true),
    SupplierProductModel(name: 'Linen Blend Fabric', subtitle: 'Soft•Breathable•Summer Wear', rating: 4.6, reviewCount: 135, country: 'Italy', countryFlag: '🇮🇹', isVerified: true, isReadyStock: true, isEcoFriendly: true, manufacturerYears: '8+', imageCount: 12),
    SupplierProductModel(name: 'Linen Blend Fabric', subtitle: 'Soft•Breathable•Summer Wear', rating: 4.6, reviewCount: 135, country: 'Italy', countryFlag: '🇮🇹', isVerified: true, isReadyStock: true, isEcoFriendly: true, manufacturerYears: '8+', imageCount: 12),
    SupplierProductModel(name: 'Linen Blend Fabric', subtitle: 'Soft•Breathable•Summer Wear', rating: 4.6, reviewCount: 135, country: 'Italy', countryFlag: '🇮🇹', isVerified: true, isReadyStock: true, isEcoFriendly: true, manufacturerYears: '8+', imageCount: 12),
    SupplierProductModel(name: 'Linen Blend Fabric', subtitle: 'Soft•Breathable•Summer Wear', rating: 4.6, reviewCount: 135, country: 'Italy', countryFlag: '🇮🇹', isVerified: true, isReadyStock: true, isEcoFriendly: true, manufacturerYears: '8+', imageCount: 12),
    SupplierProductModel(name: 'Linen Blend Fabric', subtitle: 'Soft•Breathable•Summer Wear', rating: 4.6, reviewCount: 135, country: 'Italy', countryFlag: '🇮🇹', isVerified: true, isReadyStock: true, isEcoFriendly: true, manufacturerYears: '8+', imageCount: 12),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBlue,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 14),
                    _buildSearchBar(),
                    const SizedBox(height: 18),
                    _buildPromoBanner(),
                    const SizedBox(height: 22),
                    _buildCategoriesSection(),
                    const SizedBox(height: 22),
                    _buildSectionHeader('Recommend For You'),
                    const SizedBox(height: 12),
                    _buildFactoryCardList(_recommendedFactories),
                    const SizedBox(height: 22),
                    _buildSectionHeader('Top deals'),
                    const SizedBox(height: 12),
                    _buildFactoryCardList(_topDeals),
                    const SizedBox(height: 22),
                    _buildSupplierGrid(),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TOP BAR — Logo left, notification bell right
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FactoryBridge',
                style: TextStyle(
                  fontFamily: 'Lobster',
                  fontSize: 26,
                  color: AppColors.primaryBlue,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                'Bridging Factories to Fashion',
                style: TextStyle(
                  fontFamily: 'Lobster',
                  fontSize: 12,
                  color: AppColors.primaryBlue.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
          const Spacer(),
          // Notification bell
          IconButton(
            icon: const Icon(Icons.notifications_none, size: 28, color: Colors.black87),
            onPressed: () {
              // TODO: navigate to notifications screen
            },
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SEARCH BAR — full width
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Search here',
            hintStyle: TextStyle(color: AppColors.labelGray, fontSize: 15),
            prefixIcon: Icon(Icons.search, color: AppColors.labelGray),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 14),
          ),
          // TODO: call GET /search?q=value from backend
          onChanged: (value) {},
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PROMO BANNER
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildPromoBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 170,
        decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // Right side — TODO: replace with real promo image asset
            Positioned(
              right: 0, top: 0, bottom: 0, width: 210,
              child: Row(
                children: [
                  Expanded(child: Container(color: const Color(0xFFAAAAAA))),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(child: Container(color: const Color(0xFFCC3333))),
                        Expanded(child: Container(color: const Color(0xFF222222))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Left: promo text
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Unlock\n50% off',
                    style: TextStyle(color: Colors.white, fontSize: 24, fontFamily: 'Crimson', fontWeight: FontWeight.w700, height: 1.2)),
                  const SizedBox(height: 4),
                  const Text('when you orders of\n200+ units',
                    style: TextStyle(color: Color(0xFFFF6B6B), fontSize: 12, fontFamily: 'Crimson')),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () {
                      // TODO: navigate to promo/shop screen
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: const Text('Shop Now',
                        style: TextStyle(color: Colors.black, fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 13)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // CATEGORIES — 2 horizontal scrolling rows with real square image tiles
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildCategoriesSection() {
    final row1 = _categories.sublist(0, 4);
    final row2 = _categories.sublist(4);
    return Column(
      children: [
        _buildCategoryRow(row1),
        const SizedBox(height: 14),
        _buildCategoryRow(row2),
      ],
    );
  }

  Widget _buildCategoryRow(List<CategoryItem> items) {
    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final cat = items[index];
          return GestureDetector(
            onTap: () {
              // TODO: navigate to category screen, pass cat.name
            },
            child: Container(
              width: 90,
              margin: const EdgeInsets.only(right: 10),
              child: Column(
                children: [
                  // Square image tile — rounded corners like screenshot
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 78,
                      height: 78,
                      // TODO: replace with Image.network(cat.imageUrl, fit: BoxFit.cover)
                      color: cat.placeholderColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cat.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'Crimson', fontSize: 11, color: Colors.black87),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SECTION HEADER
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(title,
        style: const TextStyle(
          fontFamily: 'Crimson',
          fontWeight: FontWeight.w700,
          fontSize: 22,
          color: Colors.black87,
        )),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // FACTORY CARD LIST — horizontal scroll
  // Cards show: image, Bestseller badge, favorite, rating, FactoryName,
  // description, and "View Items →" brown button at bottom
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildFactoryCardList(List<FactoryCardModel> factories) {
    return SizedBox(
      height: 320,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: factories.length,
        itemBuilder: (context, index) => _buildFactoryCard(factories, index),
      ),
    );
  }

  Widget _buildFactoryCard(List<FactoryCardModel> list, int index) {
    final factory = list[index];
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Image area ──
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                child: Container(
                  height: 150,
                  width: double.infinity,
                  // TODO: replace with Image.network(factory.imageUrl, fit: BoxFit.cover)
                  color: const Color(0xFFD4C4B0),
                  child: const Icon(Icons.image, color: Colors.white54, size: 40),
                ),
              ),
              // Bestseller badge
              if (factory.isBestSeller)
                Positioned(
                  top: 10, left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20)),
                    child: const Text('Bestseller',
                      style: TextStyle(color: Colors.white, fontSize: 10, fontFamily: 'Crimson', fontWeight: FontWeight.w700)),
                  ),
                ),
              // Favorite button
              Positioned(
                top: 8, right: 8,
                child: GestureDetector(
                  onTap: () {
                    setState(() => list[index].isFavorite = !list[index].isFavorite);
                    // TODO: POST /favorites with factory.id
                  },
                  child: Container(
                    width: 30, height: 30,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      list[index].isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: 16,
                      color: list[index].isFavorite ? Colors.red : Colors.black54,
                    ),
                  ),
                ),
              ),
              // Rating badge bottom-left
              Positioned(
                bottom: 8, left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 4)],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(factory.rating.toString(),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const SizedBox(width: 2),
                      const Icon(Icons.star, size: 12, color: Color(0xFFB5451B)),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ── Info ──
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(factory.factoryName,
                    style: const TextStyle(fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 14, color: Colors.black87)),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Text(factory.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: 'Crimson', fontSize: 11, color: Colors.black54)),
                  ),
                  const SizedBox(height: 8),
                  // View Items button — brown/beige color matching screenshot
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B6914),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        elevation: 0,
                      ),
                      onPressed: () {
                        // TODO: navigate to factory detail/items screen with factory.id
                      },
                      icon: const SizedBox.shrink(),
                      label: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text('View Items',
                            style: TextStyle(color: Colors.white, fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 13)),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward, size: 14, color: Colors.white),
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
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SUPPLIER GRID — 2 columns
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildSupplierGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _supplierProducts.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.58,
        ),
        itemBuilder: (context, index) => _buildSupplierCard(index),
      ),
    );
  }

  Widget _buildSupplierCard(int index) {
    final s = _supplierProducts[index];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Container(
                  height: 120, width: double.infinity,
                  // TODO: replace with Image.network(s.imageUrl, fit: BoxFit.cover)
                  color: const Color(0xFFCCCCCC),
                  child: const Icon(Icons.image, color: Colors.white54, size: 36),
                ),
              ),
              if (s.isBestSeller)
                Positioned(
                  top: 8, left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(12)),
                    child: const Text('Bestseller',
                      style: TextStyle(color: Colors.white, fontSize: 9, fontFamily: 'Crimson', fontWeight: FontWeight.w700)),
                  ),
                ),
              // Image count badge
              Positioned(
                bottom: 8, right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.image_outlined, size: 10, color: Colors.white),
                      const SizedBox(width: 2),
                      Text('${s.imageCount}+',
                        style: const TextStyle(color: Colors.white, fontSize: 9, fontFamily: 'Crimson')),
                    ],
                  ),
                ),
              ),
              // Favorite
              Positioned(
                top: 8, right: 8,
                child: GestureDetector(
                  onTap: () {
                    setState(() => _supplierProducts[index].isFavorite = !_supplierProducts[index].isFavorite);
                    // TODO: POST /favorites with supplier.id
                  },
                  child: Container(
                    width: 26, height: 26,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      s.isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: 14,
                      color: s.isFavorite ? Colors.red : Colors.black54,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.name,
                    style: const TextStyle(fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 13, color: Colors.black87)),
                  Text(s.subtitle,
                    style: const TextStyle(fontFamily: 'Crimson', fontSize: 10, color: Color(0xFFB5451B))),
                  const SizedBox(height: 4),
                  // Rating row
                  Row(
                    children: [
                      const Icon(Icons.star, size: 11, color: Color(0xFFFFC107)),
                      const SizedBox(width: 2),
                      Text('${s.rating}',
                        style: const TextStyle(fontSize: 10, fontFamily: 'Crimson', fontWeight: FontWeight.w700)),
                      Text(' (${s.reviewCount})',
                        style: const TextStyle(fontSize: 10, fontFamily: 'Crimson', color: Colors.black54)),
                      const SizedBox(width: 3),
                      Text(s.countryFlag, style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: Text(s.country,
                          style: const TextStyle(fontSize: 10, fontFamily: 'Crimson', color: Colors.black54),
                          overflow: TextOverflow.ellipsis),
                      ),
                      if (s.isVerified) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.verified, size: 11, color: Color(0xFF4B6C92)),
                        const SizedBox(width: 2),
                        const Flexible(
                          child: Text('verified supplier',
                            style: TextStyle(fontSize: 9, fontFamily: 'Crimson', color: Color(0xFF4B6C92)),
                            overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 5),
                  // Tags
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      if (s.isReadyStock)
                        _buildTag('Ready Stock', const Color(0xFFEEF4FF), const Color(0xFF4B6C92), Icons.inventory_2_outlined),
                      if (s.isEcoFriendly)
                        _buildTag('Eco Friendly', const Color(0xFFEEF8EE), const Color(0xFF3A7D44), Icons.eco_outlined),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text('Manufacturer . ${s.manufacturerYears} Years',
                    style: const TextStyle(fontSize: 10, fontFamily: 'Crimson', color: Colors.black45)),
                  const Spacer(),
                  // Sample Request button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        elevation: 0,
                      ),
                      onPressed: () {
                        // TODO: POST /sample-requests with supplier.id
                      },
                      child: const Text('Sample Request',
                        style: TextStyle(color: Colors.white, fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 12)),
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

  Widget _buildTag(String label, Color bg, Color textColor, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 9, color: textColor),
          const SizedBox(width: 2),
          Text(label,
            style: TextStyle(fontSize: 9, fontFamily: 'Crimson', color: textColor, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BOTTOM NAV — 4 plain icons in white pill container (matches screenshot 3)
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildBottomNavBar() {
    final navIcons = [
      Icons.home_outlined,
      Icons.search,
      Icons.chat_bubble_outline,
      Icons.tune,
    ];

    return Container(
      color: const Color(0xFFE8E8E8), // light gray page background behind pill
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
          child: Container(
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 10, offset: const Offset(0, 2))],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(navIcons.length, (index) {
                final isSelected = _selectedNavIndex == index;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedNavIndex = index);
                    // TODO: navigate to corresponding screen
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Icon(
                      navIcons[index],
                      size: 24,
                      color: isSelected ? AppColors.primaryBlue : Colors.black54,
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
