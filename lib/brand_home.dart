import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'settings_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// DATA MODELS
// ─────────────────────────────────────────────────────────────────────────────

class FactoryListingModel {
  final String factoryName;
  final String description;
  final double rating;
  final bool isBestSeller;
  bool isFavorite;

  FactoryListingModel({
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
  final IconData icon;
  final Color color;
  const CategoryItem({
    required this.name,
    required this.icon,
    required this.color,
  });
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

  // ── Categories — TODO: replace icon/color with real network images from backend ──
  final List<CategoryItem> _categories = const [
    CategoryItem(
      name: 'Fabric materials',
      icon: Icons.layers,
      color: Color(0xFF5B8DB8),
    ),
    CategoryItem(
      name: 'Garment Accessories',
      icon: Icons.design_services,
      color: Color(0xFF4A4A4A),
    ),
    CategoryItem(
      name: 'Footwear Mat...',
      icon: Icons.directions_walk,
      color: Color(0xFF6B8CBA),
    ),
    CategoryItem(
      name: 'Bag Materials',
      icon: Icons.shopping_bag,
      color: Color(0xFFB87333),
    ),
    CategoryItem(name: 'Printing', icon: Icons.print, color: Color(0xFF7CB87F)),
    CategoryItem(
      name: 'Home Material',
      icon: Icons.home,
      color: Color(0xFF8B7355),
    ),
    CategoryItem(
      name: 'Decor Materials',
      icon: Icons.chair,
      color: Color(0xFF6B9080),
    ),
    CategoryItem(
      name: 'Food Ingredients',
      icon: Icons.restaurant,
      color: Color(0xFFD4615A),
    ),
  ];

  // ── TODO: replace with API call — GET /factories/recommended ──
  final List<FactoryListingModel> _recommendedFactories = [
    FactoryListingModel(
      factoryName: 'FactoryName',
      description:
          'Description Description Description Description Description Description Description',
      rating: 4.1,
      isBestSeller: true,
    ),
    FactoryListingModel(
      factoryName: 'FactoryName',
      description:
          'Description Description Description Description Description Description Description',
      rating: 4.1,
    ),
    FactoryListingModel(
      factoryName: 'FactoryName',
      description:
          'Description Description Description Description Description Description Description',
      rating: 4.1,
    ),
  ];

  // ── TODO: replace with API call — GET /factories/top-deals ──
  final List<FactoryListingModel> _topDeals = [
    FactoryListingModel(
      factoryName: 'FactoryName',
      description:
          'Description Description Description Description Description Description Description',
      rating: 4.1,
      isBestSeller: true,
    ),
    FactoryListingModel(
      factoryName: 'FactoryName',
      description:
          'Description Description Description Description Description Description Description',
      rating: 4.1,
    ),
    FactoryListingModel(
      factoryName: 'FactoryName',
      description:
          'Description Description Description Description Description Description Description',
      rating: 4.1,
    ),
  ];

  // ── TODO: replace with API call — GET /suppliers/listings ──
  final List<SupplierProductModel> _supplierProducts = [
    SupplierProductModel(
      name: 'Linen Blend Fabric',
      subtitle: 'Soft•Breathable•Summer Wear',
      rating: 4.6,
      reviewCount: 135,
      country: 'Italy',
      countryFlag: '🇮🇹',
      isVerified: true,
      isReadyStock: true,
      isEcoFriendly: true,
      manufacturerYears: '8+',
      imageCount: 12,
      isBestSeller: true,
    ),
    SupplierProductModel(
      name: 'Linen Blend Fabric',
      subtitle: 'Soft•Breathable•Summer Wear',
      rating: 4.6,
      reviewCount: 135,
      country: 'Italy',
      countryFlag: '🇮🇹',
      isVerified: true,
      isReadyStock: true,
      isEcoFriendly: true,
      manufacturerYears: '8+',
      imageCount: 12,
    ),
    SupplierProductModel(
      name: 'Linen Blend Fabric',
      subtitle: 'Soft•Breathable•Summer Wear',
      rating: 4.6,
      reviewCount: 135,
      country: 'Italy',
      countryFlag: '🇮🇹',
      isVerified: true,
      isReadyStock: true,
      isEcoFriendly: true,
      manufacturerYears: '8+',
      imageCount: 12,
    ),
    SupplierProductModel(
      name: 'Linen Blend Fabric',
      subtitle: 'Soft•Breathable•Summer Wear',
      rating: 4.6,
      reviewCount: 135,
      country: 'Italy',
      countryFlag: '🇮🇹',
      isVerified: true,
      isReadyStock: true,
      isEcoFriendly: true,
      manufacturerYears: '8+',
      imageCount: 12,
    ),
    SupplierProductModel(
      name: 'Linen Blend Fabric',
      subtitle: 'Soft•Breathable•Summer Wear',
      rating: 4.6,
      reviewCount: 135,
      country: 'Italy',
      countryFlag: '🇮🇹',
      isVerified: true,
      isReadyStock: true,
      isEcoFriendly: true,
      manufacturerYears: '8+',
      imageCount: 12,
    ),
    SupplierProductModel(
      name: 'Linen Blend Fabric',
      subtitle: 'Soft•Breathable•Summer Wear',
      rating: 4.6,
      reviewCount: 135,
      country: 'Italy',
      countryFlag: '🇮🇹',
      isVerified: true,
      isReadyStock: true,
      isEcoFriendly: true,
      manufacturerYears: '8+',
      imageCount: 12,
    ),
    SupplierProductModel(
      name: 'Linen Blend Fabric',
      subtitle: 'Soft•Breathable•Summer Wear',
      rating: 4.6,
      reviewCount: 135,
      country: 'Italy',
      countryFlag: '🇮🇹',
      isVerified: true,
      isReadyStock: true,
      isEcoFriendly: true,
      manufacturerYears: '8+',
      imageCount: 12,
    ),
    SupplierProductModel(
      name: 'Linen Blend Fabric',
      subtitle: 'Soft•Breathable•Summer Wear',
      rating: 4.6,
      reviewCount: 135,
      country: 'Italy',
      countryFlag: '🇮🇹',
      isVerified: true,
      isReadyStock: true,
      isEcoFriendly: true,
      manufacturerYears: '8+',
      imageCount: 12,
    ),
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
            _buildTopBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 14),
                    _buildSearchBar(),
                    const SizedBox(height: 18),
                    _buildPromoBanner(),
                    const SizedBox(height: 20),
                    _buildCategoriesSection(),
                    const SizedBox(height: 20),
                    _buildSectionHeader('Recommend For You'),
                    const SizedBox(height: 12),
                    _buildHorizontalListingList(_recommendedFactories, isTopDeal: false),
                    const SizedBox(height: 20),
                    _buildSectionHeader('Top deals'),
                    const SizedBox(height: 12),
                    _buildHorizontalListingList(_topDeals, isTopDeal: true),
                    const SizedBox(height: 20),
                    _buildSupplierGrid(),
                    const SizedBox(height: 8),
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
  // TOP BAR
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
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
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, SettingsScreen.routeName),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.settings,
                color: AppColors.labelGray,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SEARCH BAR
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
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
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // Right side: TODO replace with real promo image asset
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 210,
              child: Row(
                children: [
                  Expanded(child: Container(color: const Color(0xFFAAAAAA))),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(color: const Color(0xFFCC3333)),
                        ),
                        Expanded(
                          child: Container(color: const Color(0xFF222222)),
                        ),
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
                  const Text(
                    'Unlock\n50% off',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'when you orders of\n200+ units',
                    style: TextStyle(
                      color: Color(0xFFFF6B6B),
                      fontSize: 12,
                      fontFamily: 'Crimson',
                    ),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () {
                      // TODO: navigate to promo/shop screen
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Shop Now',
                        style: TextStyle(
                          color: Colors.black,
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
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
  // CATEGORIES — 2 horizontal rows
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildCategoriesSection() {
    final row1 = _categories.sublist(0, 4);
    final row2 = _categories.sublist(4);
    return Column(
      children: [
        _buildCategoryRow(row1),
        const SizedBox(height: 12),
        _buildCategoryRow(row2),
      ],
    );
  }

  Widget _buildCategoryRow(List<CategoryItem> items) {
    return SizedBox(
      height: 108,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final cat = items[index];
          return GestureDetector(
            onTap: () {
              // TODO: navigate to category detail, pass cat.name
            },
            child: SizedBox(
              width: 88,
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      // TODO: replace with Image.network(cat.imageUrl) from backend
                      color: cat.color.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(cat.icon, size: 32, color: cat.color),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cat.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 11,
                      color: Colors.black87,
                    ),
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
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Crimson',
          fontWeight: FontWeight.w700,
          fontSize: 22,
          color: Colors.black87,
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // HORIZONTAL FACTORY LISTING CARDS  (Recommend / Top Deals)
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildHorizontalListingList(
    List<FactoryListingModel> listings, {
    required bool isTopDeal,
  }) {
    return SizedBox(
      height: 310,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: listings.length,
        itemBuilder: (context, index) =>
            _buildListingCard(listings, index, isTopDeal: isTopDeal),
      ),
    );
  }

  Widget _buildListingCard(
    List<FactoryListingModel> list,
    int index, {
    required bool isTopDeal,
  }) {
    final item = list[index];

    // Top deals image placeholder has a slightly different tint
    final imagePlaceholderColor = isTopDeal
        ? const Color(0xFF7A6050)
        : const Color(0xFFD4C4B0);

    return Container(
      width: 185,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Image area ──
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Container(
                  height: 150,
                  width: double.infinity,
                  color: imagePlaceholderColor,
                  // TODO: replace with Image.network(item.imageUrl, fit: BoxFit.cover)
                  child: const Icon(
                    Icons.image,
                    color: Colors.white54,
                    size: 40,
                  ),
                ),
              ),
              // Bestseller badge
              if (item.isBestSeller)
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Bestseller',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              // Favorite heart
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    setState(
                      () => list[index].isFavorite = !list[index].isFavorite,
                    );
                    // TODO: POST /favorites with factory.id
                  },
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      list[index].isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      size: 16,
                      color: list[index].isFavorite
                          ? Colors.red
                          : Colors.black54,
                    ),
                  ),
                ),
              ),
              // Rating badge
              Positioned(
                bottom: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(color: AppColors.cardShadow, blurRadius: 4),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.rating.toString(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.star,
                        size: 12,
                        color: Color(0xFFB5451B),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ── Text content ──
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Factory name
                  Text(
                    item.factoryName,
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Description
                  Expanded(
                    child: Text(
                      item.description,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // View Items button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        elevation: 0,
                      ),
                      onPressed: () {
                        // TODO: navigate to factory detail / item listing
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'View Items',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'Crimson',
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward,
                            size: 14,
                            color: Colors.white,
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
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Container(
                  height: 120,
                  width: double.infinity,
                  color: const Color(0xFFCCCCCC),
                  // TODO: replace with Image.network(s.imageUrl, fit: BoxFit.cover)
                  child: const Icon(
                    Icons.image,
                    color: Colors.white54,
                    size: 36,
                  ),
                ),
              ),
              if (s.isBestSeller)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Bestseller',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.image_outlined,
                        size: 10,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${s.imageCount}+',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontFamily: 'Crimson',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    setState(
                      () => _supplierProducts[index].isFavorite =
                          !_supplierProducts[index].isFavorite,
                    );
                    // TODO: POST /favorites with supplier.id
                  },
                  child: Container(
                    width: 26,
                    height: 26,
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
                  Text(
                    s.name,
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    s.subtitle,
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 10,
                      color: Color(0xFFB5451B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Rating row
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        size: 11,
                        color: Color(0xFFFFC107),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${s.rating}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        ' (${s.reviewCount})',
                        style: const TextStyle(
                          fontSize: 10,
                          fontFamily: 'Crimson',
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Text(s.countryFlag, style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          s.country,
                          style: const TextStyle(
                            fontSize: 10,
                            fontFamily: 'Crimson',
                            color: Colors.black54,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (s.isVerified) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified,
                          size: 11,
                          color: Color(0xFF4B6C92),
                        ),
                        const SizedBox(width: 2),
                        const Text(
                          'verified supplier',
                          style: TextStyle(
                            fontSize: 9,
                            fontFamily: 'Crimson',
                            color: Color(0xFF4B6C92),
                          ),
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
                        _buildTag(
                          'Ready Stock',
                          const Color(0xFFEEF4FF),
                          const Color(0xFF4B6C92),
                          Icons.inventory_2_outlined,
                        ),
                      if (s.isEcoFriendly)
                        _buildTag(
                          'Eco Friendly',
                          const Color(0xFFEEF8EE),
                          const Color(0xFF3A7D44),
                          Icons.eco_outlined,
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Manufacturer . ${s.manufacturerYears} Years',
                    style: const TextStyle(
                      fontSize: 10,
                      fontFamily: 'Crimson',
                      color: Colors.black45,
                    ),
                  ),
                  const Spacer(),
                  // Sample Request button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        elevation: 0,
                      ),
                      onPressed: () {
                        // TODO: POST /sample-requests with supplier.id
                      },
                      child: const Text(
                        'Sample Request',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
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

  Widget _buildTag(String label, Color bg, Color textColor, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 9, color: textColor),
          const SizedBox(width: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontFamily: 'Crimson',
              color: textColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BOTTOM NAV
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildBottomNavBar() {
    final navItems = [
      _NavItem(icon: Icons.home_rounded, label: 'Home'),
      _NavItem(icon: Icons.search, label: 'Search'),
      _NavItem(icon: Icons.list_alt_outlined, label: 'Orders'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(navItems.length, (index) {
              final item = navItems[index];
              final isSelected = _selectedNavIndex == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedNavIndex = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.lightBlue
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.icon,
                        size: 22,
                        color: isSelected
                            ? AppColors.primaryBlue
                            : AppColors.labelGray,
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 6),
                        Text(
                          item.label,
                          style: const TextStyle(
                            color: AppColors.primaryBlue,
                            fontFamily: 'Crimson',
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  _NavItem({required this.icon, required this.label});
}