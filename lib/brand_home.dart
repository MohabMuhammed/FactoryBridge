import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'category_result.dart';
import 'settings_screen.dart';
import 'factory_view.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MODELS
// ─────────────────────────────────────────────────────────────────────────────

class FactoryListingModel {
  final String id;
  final String factoryName;
  final String description;
  final String imageUrl;
  final double rating;
  final bool isBestSeller;
  bool isFavorite;

  FactoryListingModel({
    required this.id,
    required this.factoryName,
    required this.description,
    required this.imageUrl,
    required this.rating,
    this.isBestSeller = false,
    this.isFavorite = false,
  });

  factory FactoryListingModel.fromJson(Map<String, dynamic> json) {
    return FactoryListingModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      factoryName:
          json['name'] as String? ??
          json['factoryName'] as String? ??
          'FactoryName',
      description:
          json['description'] as String? ?? 'Description not available',
      imageUrl:
          json['imageUrl'] as String? ?? json['image_url'] as String? ?? '',
      rating: (json['rating'] is num
          ? (json['rating'] as num).toDouble()
          : 0.0),
      isBestSeller: json['isBestSeller'] as bool? ?? false,
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }
}

class SupplierProductModel {
  final String name, subtitle, country, countryFlag, manufacturerYears;
  final double rating;
  final int reviewCount, imageCount;
  final bool isVerified, isReadyStock, isEcoFriendly, isBestSeller;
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
  final String name, imagePath;
  const CategoryItem({required this.name, required this.imagePath});
}

// ─────────────────────────────────────────────────────────────────────────────
// SCREEN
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

  // 12 unique categories using distinct icons
  static const _categories = [
    CategoryItem(
      name: 'Fabric Materials',
      imagePath: 'assets/Fabric Materials.png',
    ),
    CategoryItem(
      name: 'Garment Accessories',
      imagePath: 'assets/Garment Accessories.png',
    ),
    CategoryItem(
      name: 'Footwear Materials',
      imagePath: 'assets/Footwear Materials.png',
    ),
    CategoryItem(name: 'Bag Materials', imagePath: 'assets/Bag Materials.png'),
    CategoryItem(
      name: 'Printing Supplies',
      imagePath: 'assets/Printing Supplies.png',
    ),
    CategoryItem(
      name: 'Home Materials',
      imagePath: 'assets/Home Materials.png',
    ),
    CategoryItem(
      name: 'Decor Materials',
      imagePath: 'assets/Decor Materials.png',
    ),
    CategoryItem(name: 'Equipments', imagePath: 'assets/Equipments.jpg'),
    CategoryItem(name: 'Cosmetics', imagePath: 'assets/Cosmetics.jpg'),
    CategoryItem(
      name: 'Handmade Supplies',
      imagePath: 'assets/Handmade Supplies.jpg',
    ),
    CategoryItem(name: 'Packaging', imagePath: 'assets/Packaging.jpg'),
    CategoryItem(name: 'Tools', imagePath: 'assets/Tools.jpg'),
  ];

  // 3 placeholder card images until backend image URLs are provided.
  static const _cardImages = [
    'assets/Rectangle 32.png',
    'assets/Rectangle 32 (1).png',
    'assets/Rectangle 32 (2).png',
  ];

  late final List<FactoryListingModel> _recommendedFactories = [
    for (var i = 0; i < 9; i++)
      FactoryListingModel(
        id: 'factory_rec_${i + 1}',
        factoryName: 'FactoryName',
        description:
            'Quality production, fast turnaround, trusted by global brands.',
        imageUrl: _cardImages[i % 3],
        rating: 4.1,
        isBestSeller: i == 0,
      ),
  ];

  late final List<FactoryListingModel> _topDeals = [
    for (var i = 0; i < 9; i++)
      FactoryListingModel(
        id: 'factory_deal_${i + 1}',
        factoryName: 'FactoryName',
        description:
            'Reliable manufacturing with verified sourcing and competitive pricing.',
        imageUrl: _cardImages[(i + 1) % 3],
        rating: 4.2,
        isBestSeller: i == 0,
      ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Stack(
        children: [
          Container(
            color: AppColors.lightBlue,
            child: SafeArea(
              child: Column(
                children: [
                  _buildTopBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 140),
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
                          _buildHorizontalCards(_recommendedFactories),
                          const SizedBox(height: 20),
                          _buildSectionHeader('Top deals'),
                          const SizedBox(height: 12),
                          _buildHorizontalCards(_topDeals),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildFloatingNavBar(),
          ),
        ],
      ),
    );
  }

  // ── Top Bar
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FactoryBridge',
                    style: TextStyle(
                      fontFamily: 'Lobster',
                      fontSize: 28,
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
              IconButton(
                icon: const Icon(
                  Icons.notifications_none,
                  size: 26,
                  color: Colors.black87,
                ),
                onPressed: () {}, // TODO: navigate to notifications
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Search Bar ──
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 50,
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
                  hintStyle: TextStyle(
                    color: AppColors.labelGray,
                    fontSize: 15,
                  ),
                  prefixIcon: Icon(Icons.search, color: AppColors.labelGray),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
                onChanged: (v) {}, // TODO: GET /search?q=v
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(Icons.filter_list, color: Colors.white),
              onPressed: () {
                // TODO: open filter panel
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── Promo Banner ──
  Widget _buildPromoBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 170,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 195,
              child: Row(
                children: [
                  Expanded(child: Container(color: const Color(0xFF8A8A8A))),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(color: const Color(0xFFCC3333)),
                        ),
                        Expanded(
                          child: Container(color: const Color(0xFF2A2A2A)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 178,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 8, 0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Unlock\n50% off',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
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
                        fontSize: 11,
                        fontFamily: 'Crimson',
                      ),
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () {}, // TODO: navigate to promo
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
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
      ),
    );
  }

  // ── Categories — 2 swipeable rows ──
  Widget _buildCategoriesSection() {
    final half = _categories.length ~/ 2;
    return Column(
      children: [
        _buildCategoryRow(_categories.sublist(0, half)),
        const SizedBox(height: 12),
        _buildCategoryRow(_categories.sublist(half)),
      ],
    );
  }

  Widget _buildCategoryRow(List<CategoryItem> items) {
    return SizedBox(
      height: 104,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final cat = items[i];
          return GestureDetector(
            onTap: () {
              Navigator.pushNamed(
                context,
                CategoryResultsScreen.routeName,
                arguments: cat.name,
              );
            },
            child: SizedBox(
              width: 86,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      cat.imagePath,
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.image,
                          color: AppColors.primaryBlue,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    cat.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 10,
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

  // ── Section Header ──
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

  // ── Horizontal Cards — Recommend / Top Deals ──
  Widget _buildHorizontalCards(List<FactoryListingModel> list) {
    return SizedBox(
      height: 300,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: list.length,
        itemBuilder: (_, i) => _buildListingCard(list, i),
      ),
    );
  }

  Widget _buildListingCard(List<FactoryListingModel> list, int i) {
    final item = list[i];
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
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: item.imageUrl.isEmpty
                    ? Container(
                        height: 145,
                        color: const Color(0xFFD4C4B0),
                        child: const Icon(
                          Icons.image,
                          color: Colors.white54,
                          size: 40,
                        ),
                      )
                    : item.imageUrl.startsWith('http')
                    ? Image.network(
                        item.imageUrl,
                        height: 145,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 145,
                          color: const Color(0xFFD4C4B0),
                          child: const Icon(
                            Icons.image,
                            color: Colors.white54,
                            size: 40,
                          ),
                        ),
                      )
                    : Image.asset(
                        item.imageUrl,
                        height: 145,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 145,
                          color: const Color(0xFFD4C4B0),
                          child: const Icon(
                            Icons.image,
                            color: Colors.white54,
                            size: 40,
                          ),
                        ),
                      ),
              ),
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
                      'BestFactory',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () =>
                      setState(() => list[i].isFavorite = !list[i].isFavorite),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      list[i].isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      size: 16,
                      color: list[i].isFavorite ? Colors.red : Colors.black54,
                    ),
                  ),
                ),
              ),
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
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          FactoryViewScreen.routeName,
                          arguments: item,
                        );
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'View',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'Crimson',
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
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

  // ── Floating Pill Nav Bar ──
  Future<void> _handleNavTap(int index) async {
    setState(() => _selectedNavIndex = index);
    if (index == 3) {
      await Navigator.pushNamed(context, SettingsScreen.routeName);
      if (!mounted) return;
      setState(() => _selectedNavIndex = 0);
    }
  }

  Widget _buildFloatingNavBar() {
    const iconAssets = [
      'assets/Home Icon.png',
      'assets/Search Icon.png',
      'assets/Chat Icon.png',
      'assets/Menu Icon.png',
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const bubbleSize = 52.0;
          final cellWidth = constraints.maxWidth / iconAssets.length;
          final bubbleLeft =
              cellWidth * (_selectedNavIndex + 0.5) - bubbleSize / 2;
          return Container(
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 270),
                  curve: Curves.easeOutQuad,
                  left: bubbleLeft,
                  top: (64 - bubbleSize) / 2,
                  width: bubbleSize,
                  height: bubbleSize,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.lightBlue,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Row(
                  children: List.generate(iconAssets.length, (i) {
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => _handleNavTap(i),
                        behavior: HitTestBehavior.opaque,
                        child: SizedBox(
                          height: 64,
                          child: Center(
                            child: ColorFiltered(
                              colorFilter: const ColorFilter.mode(
                                AppColors.iconBlue,
                                BlendMode.srcIn,
                              ),
                              child: Image.asset(
                                iconAssets[i],
                                width: 24,
                                height: 24,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
