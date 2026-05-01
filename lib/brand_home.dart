import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'settings_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// DATA MODELS  (replace with real API models when backend is ready)
// ─────────────────────────────────────────────────────────────────────────────

class ProductModel {
  final String name;
  final String description;
  final double price;
  final double rating;
  final bool isBestSeller;
  final bool isFavorite;

  const ProductModel({
    required this.name,
    required this.description,
    required this.price,
    required this.rating,
    this.isBestSeller = false,
    this.isFavorite = false,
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

  // ── TODO: replace with API call ──
  final List<ProductModel> _recommendedProducts = const [
    ProductModel(
      name: 'product',
      description:
          'Description Description Description Description Description Description Description',
      price: 2110,
      rating: 4.1,
      isBestSeller: true,
      isFavorite: false,
    ),
    ProductModel(
      name: 'product',
      description:
          'Description Description Description Description Description Description Description',
      price: 2110,
      rating: 4.1,
      isFavorite: false,
    ),
    ProductModel(
      name: 'product',
      description:
          'Description Description Description Description Description Description Description',
      price: 2110,
      rating: 4.1,
      isFavorite: false,
    ),
  ];

  // Tracks favorite state locally until backend wires up
  late List<bool> _favoriteStates;

  @override
  void initState() {
    super.initState();
    _favoriteStates = _recommendedProducts.map((p) => p.isFavorite).toList();
  }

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
            // ── Top bar ──
            _buildTopBar(context),

            // ── Scrollable content ──
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    // Search + filter row
                    _buildSearchRow(),
                    const SizedBox(height: 20),
                    // Promo banner
                    _buildPromoBanner(),
                    const SizedBox(height: 20),
                    // Recommended section
                    _buildSectionHeader('Recommend For You'),
                    const SizedBox(height: 12),
                    _buildProductList(),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ── Bottom Navigation Bar ──
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // WIDGETS
  // ─────────────────────────────────────────────────────────────────────────

  /// Top bar: logo + settings avatar
  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo text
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
          // Settings avatar button
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, SettingsScreen.routeName);
            },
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

  /// Search field + filter button
  Widget _buildSearchRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // Search field
          Expanded(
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
                  hintStyle: TextStyle(
                    color: AppColors.labelGray,
                    fontSize: 15,
                  ),
                  prefixIcon: Icon(Icons.search, color: AppColors.labelGray),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
                // TODO: hook up search logic with backend
                onChanged: (value) {},
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Filter button
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(Icons.tune, color: Colors.white),
              onPressed: () {
                // TODO: open filter bottom sheet
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Promotional banner "Unlock 50% off"
  Widget _buildPromoBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // Right side: fabric image placeholder
            // TODO: replace with real promo image asset
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 200,
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF8B4513), // placeholder brown
                ),
                child: Row(
                  children: [
                    Expanded(child: Container(color: const Color(0xFFCCCCCC))),
                    Expanded(child: Container(color: const Color(0xFFFF4444))),
                  ],
                ),
              ),
            ),
            // Left side: promo text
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
                      fontSize: 12,
                      fontFamily: 'Crimson',
                    ),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () {
                      // TODO: navigate to shop/browse screen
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

  /// Section header with optional "See all" link
  Widget _buildSectionHeader(String title, {VoidCallback? onSeeAll}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 20,
              color: Colors.black87,
            ),
          ),
          const Spacer(),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: const Text(
                'See all',
                style: TextStyle(
                  color: AppColors.primaryBlue,
                  fontFamily: 'Crimson',
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Horizontally scrolling product cards
  Widget _buildProductList() {
    return SizedBox(
      height: 280,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _recommendedProducts.length,
        itemBuilder: (context, index) {
          return _buildProductCard(_recommendedProducts[index], index);
        },
      ),
    );
  }

  /// Single product card
  Widget _buildProductCard(ProductModel product, int index) {
    return Container(
      width: 180,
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
          // ── Product image area ──
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Container(
                  height: 140,
                  width: double.infinity,
                  color: const Color(
                    0xFFD4C4B0,
                  ), // TODO: replace with Image.network(product.imageUrl)
                  child: const Icon(
                    Icons.image,
                    color: Colors.white54,
                    size: 40,
                  ),
                ),
              ),
              // Best Seller badge
              if (product.isBestSeller)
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
                      'Best Seller',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              // Favorite button
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _favoriteStates[index] = !_favoriteStates[index];
                    });
                    // TODO: call backend to toggle favorite
                  },
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _favoriteStates[index]
                          ? Icons.favorite
                          : Icons.favorite_border,
                      size: 16,
                      color: _favoriteStates[index]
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
                        product.rating.toString(),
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

          // ── Product info ──
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  product.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      'EGP${product.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                    const Spacer(),
                    // Add to cart
                    GestureDetector(
                      onTap: () {
                        // TODO: add to cart via backend
                      },
                      child: const Icon(
                        Icons.add_shopping_cart,
                        size: 22,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Bottom navigation bar
  Widget _buildBottomNavBar() {
    const navItems = [
      _NavItem(icon: Icons.home_rounded, label: 'Home'),
      _NavItem(icon: Icons.search, label: 'Search'),
      _NavItem(icon: Icons.chat_bubble_outline, label: 'Messages'),
      _NavItem(icon: Icons.person_outline, label: 'Profile'),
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
                onTap: () {
                  setState(() => _selectedNavIndex = index);
                  // TODO: navigate to corresponding screen
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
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

// Small helper class for nav items
class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
