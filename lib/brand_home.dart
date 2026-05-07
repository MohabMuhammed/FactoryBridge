import 'package:flutter/material.dart';
import 'constants/colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MODELS
// ─────────────────────────────────────────────────────────────────────────────

class FactoryListingModel {
  final String factoryName, description, imagePath;
  final double rating;
  final bool isBestSeller;
  bool isFavorite;
  FactoryListingModel({
    required this.factoryName,
    required this.description,
    required this.imagePath,
    required this.rating,
    this.isBestSeller = false,
    this.isFavorite = false,
  });
}

class SupplierProductModel {
  final String name, subtitle, country, countryFlag, manufacturerYears;
  final double rating;
  final int reviewCount, imageCount;
  final bool isVerified, isReadyStock, isEcoFriendly, isBestSeller;
  bool isFavorite;
  SupplierProductModel({
    required this.name, required this.subtitle, required this.rating,
    required this.reviewCount, required this.country, required this.countryFlag,
    required this.isVerified, required this.isReadyStock, required this.isEcoFriendly,
    required this.manufacturerYears, required this.imageCount,
    this.isBestSeller = false, this.isFavorite = false,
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

  // 8 categories using your PNGs, duplicated to 16 for more swipe content
  static const _baseCategories = [
    CategoryItem(name: 'Fabric materials',    imagePath: 'assets/Rectangle_17__1_.png'),
    CategoryItem(name: 'Garment Accessories', imagePath: 'assets/Rectangle_18__1_.png'),
    CategoryItem(name: 'Footwear Mat...',     imagePath: 'assets/Rectangle_19__1_.png'),
    CategoryItem(name: 'Bag Materials',       imagePath: 'assets/Rectangle_20__7_.png'),
    CategoryItem(name: 'Printing',            imagePath: 'assets/Rectangle_17.png'),
    CategoryItem(name: 'Home Material',       imagePath: 'assets/Rectangle_18.png'),
    CategoryItem(name: 'Decor Materials',     imagePath: 'assets/Rectangle_19.png'),
    CategoryItem(name: 'Food Ingredients',    imagePath: 'assets/Rectangle_20__3_.png'),
  ];

  final List<CategoryItem> _categories = [..._baseCategories, ..._baseCategories];

  // 3 card images, repeated 9 times each section
  static const _cardImages = [
    'assets/Rectangle_32.png',
    'assets/Rectangle_32__1_.png',
    'assets/Rectangle_32__2_.png',
  ];

  late final List<FactoryListingModel> _recommendedFactories = [
    for (var i = 0; i < 9; i++)
      FactoryListingModel(
        factoryName: 'FactoryName',
        description: 'Description Description Description Description Description Description',
        imagePath: _cardImages[i % 3],
        rating: 4.1,
        isBestSeller: i == 0,
      ),
  ];

  late final List<FactoryListingModel> _topDeals = [
    for (var i = 0; i < 9; i++)
      FactoryListingModel(
        factoryName: 'FactoryName',
        description: 'Description Description Description Description Description Description',
        imagePath: _cardImages[i % 3],
        rating: 4.1,
        isBestSeller: i == 0,
      ),
  ];

  final List<SupplierProductModel> _supplierProducts = [
    for (var i = 0; i < 8; i++)
      SupplierProductModel(
        name: 'Linen Blend Fabric', subtitle: 'Soft•Breathable•Summer Wear',
        rating: 4.6, reviewCount: 135, country: 'Italy', countryFlag: '🇮🇹',
        isVerified: true, isReadyStock: true, isEcoFriendly: true,
        manufacturerYears: '8+', imageCount: 12, isBestSeller: false,
      ),
  ];

  @override
  void dispose() { _searchController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBlue,
      extendBody: true,
      body: SafeArea(
        child: Column(children: [
          _buildTopBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
                const SizedBox(height: 20),
                _buildSupplierGrid(),
                const SizedBox(height: 16),
              ]),
            ),
          ),
        ]),
      ),
      bottomNavigationBar: _buildFloatingNavBar(),
    );
  }

  // ── Top Bar — no settings icon ──
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('FactoryBridge', style: TextStyle(fontFamily: 'Lobster', fontSize: 28, color: AppColors.primaryBlue, fontWeight: FontWeight.w400)),
        Text('Bridging Factories to Fashion', style: TextStyle(fontFamily: 'Lobster', fontSize: 12, color: AppColors.primaryBlue.withValues(alpha: 0.75))),
      ]),
    );
  }

  // ── Search Bar ──
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 50,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 6, offset: const Offset(0, 2))]),
        child: TextField(
          controller: _searchController,
          decoration: const InputDecoration(hintText: 'Search here', hintStyle: TextStyle(color: AppColors.labelGray, fontSize: 15), prefixIcon: Icon(Icons.search, color: AppColors.labelGray), border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 14)),
          onChanged: (v) {}, // TODO: GET /search?q=v
        ),
      ),
    );
  }

  // ── Promo Banner ──
  Widget _buildPromoBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 170,
        decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.hardEdge,
        child: Stack(children: [
          Positioned(right: 0, top: 0, bottom: 0, width: 195,
            child: Row(children: [
              Expanded(child: Container(color: const Color(0xFF8A8A8A))),
              Expanded(child: Column(children: [
                Expanded(child: Container(color: const Color(0xFFCC3333))),
                Expanded(child: Container(color: const Color(0xFF2A2A2A))),
              ])),
            ]),
          ),
          Positioned(left: 0, top: 0, bottom: 0, width: 178,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 8, 0),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Unlock\n50% off', style: TextStyle(color: Colors.white, fontSize: 22, fontFamily: 'Crimson', fontWeight: FontWeight.w700, height: 1.2)),
                const SizedBox(height: 4),
                const Text('when you orders of\n200+ units', style: TextStyle(color: Color(0xFFFF6B6B), fontSize: 11, fontFamily: 'Crimson')),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () {}, // TODO: navigate to promo
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                    child: const Text('Shop Now', style: TextStyle(color: Colors.black, fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 12)),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  // ── Categories — 2 swipeable rows ──
  Widget _buildCategoriesSection() {
    final half = _categories.length ~/ 2;
    return Column(children: [
      _buildCategoryRow(_categories.sublist(0, half)),
      const SizedBox(height: 12),
      _buildCategoryRow(_categories.sublist(half)),
    ]);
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
            onTap: () {}, // TODO: navigate to category
            child: SizedBox(
              width: 86,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(cat.imagePath, width: 70, height: 70, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 70, height: 70,
                      decoration: BoxDecoration(color: AppColors.primaryBlue.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.image, color: AppColors.primaryBlue, size: 28),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(cat.name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Crimson', fontSize: 10, color: Colors.black87)),
              ]),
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
      child: Text(title, style: const TextStyle(fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 22, color: Colors.black87)),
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
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: const Offset(0, 2))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Stack(children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.asset(item.imagePath, height: 145, width: double.infinity, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(height: 145, color: const Color(0xFFD4C4B0), child: const Icon(Icons.image, color: Colors.white54, size: 40)),
            ),
          ),
          if (item.isBestSeller)
            Positioned(top: 10, left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20)),
                child: const Text('BestFactory', style: TextStyle(color: Colors.white, fontSize: 10, fontFamily: 'Crimson', fontWeight: FontWeight.w700)),
              ),
            ),
          Positioned(top: 8, right: 8,
            child: GestureDetector(
              onTap: () => setState(() => list[i].isFavorite = !list[i].isFavorite),
              child: Container(
                width: 30, height: 30,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.85), shape: BoxShape.circle),
                child: Icon(list[i].isFavorite ? Icons.favorite : Icons.favorite_border, size: 16, color: list[i].isFavorite ? Colors.red : Colors.black54),
              ),
            ),
          ),
          Positioned(bottom: 8, left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 4)]),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(item.rating.toString(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(width: 2),
                const Icon(Icons.star, size: 12, color: Color(0xFFB5451B)),
              ]),
            ),
          ),
        ]),
        Expanded(child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.factoryName, style: const TextStyle(fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 15, color: Colors.black87)),
            const SizedBox(height: 4),
            Expanded(child: Text(item.description, maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Crimson', fontSize: 11, color: Colors.black54))),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(vertical: 9), elevation: 0),
                onPressed: () {}, // TODO: navigate to factory detail
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
                  Text('View Items', style: TextStyle(color: Colors.white, fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 13)),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward, size: 14, color: Colors.white),
                ]),
              ),
            ),
          ]),
        )),
      ]),
    );
  }

  // ── Supplier Grid ──
  Widget _buildSupplierGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _supplierProducts.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.58),
        itemBuilder: (_, i) => _buildSupplierCard(i),
      ),
    );
  }

  Widget _buildSupplierCard(int i) {
    final s = _supplierProducts[i];
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: const Offset(0, 2))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Stack(children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Container(height: 120, width: double.infinity, color: const Color(0xFFCCCCCC), child: const Icon(Icons.image, color: Colors.white54, size: 36)),
            // TODO: replace with Image.network(s.imageUrl, fit: BoxFit.cover)
          ),
          if (s.isBestSeller)
            Positioned(top: 8, left: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(12)), child: const Text('Bestseller', style: TextStyle(color: Colors.white, fontSize: 9, fontFamily: 'Crimson', fontWeight: FontWeight.w700)))),
          Positioned(bottom: 8, right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(8)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.image_outlined, size: 10, color: Colors.white), const SizedBox(width: 2), Text('${s.imageCount}+', style: const TextStyle(color: Colors.white, fontSize: 9, fontFamily: 'Crimson'))]),
            ),
          ),
          Positioned(top: 8, right: 8,
            child: GestureDetector(
              onTap: () => setState(() => _supplierProducts[i].isFavorite = !_supplierProducts[i].isFavorite),
              child: Container(width: 26, height: 26, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.85), shape: BoxShape.circle), child: Icon(s.isFavorite ? Icons.favorite : Icons.favorite_border, size: 14, color: s.isFavorite ? Colors.red : Colors.black54)),
            ),
          ),
        ]),
        Expanded(child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.name, style: const TextStyle(fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 13, color: Colors.black87)),
            Text(s.subtitle, style: const TextStyle(fontFamily: 'Crimson', fontSize: 10, color: Color(0xFFB5451B))),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.star, size: 11, color: Color(0xFFFFC107)),
              const SizedBox(width: 2),
              Text('${s.rating}', style: const TextStyle(fontSize: 10, fontFamily: 'Crimson', fontWeight: FontWeight.w700)),
              Text(' (${s.reviewCount})', style: const TextStyle(fontSize: 10, fontFamily: 'Crimson', color: Colors.black54)),
              const SizedBox(width: 3),
              Text(s.countryFlag, style: const TextStyle(fontSize: 11)),
            ]),
            Row(children: [
              Flexible(child: Text(s.country, style: const TextStyle(fontSize: 10, fontFamily: 'Crimson', color: Colors.black54), overflow: TextOverflow.ellipsis)),
              if (s.isVerified) ...[const SizedBox(width: 4), const Icon(Icons.verified, size: 11, color: AppColors.linkBlue), const SizedBox(width: 2), const Text('verified supplier', style: TextStyle(fontSize: 9, fontFamily: 'Crimson', color: AppColors.linkBlue))],
            ]),
            const SizedBox(height: 5),
            Wrap(spacing: 4, runSpacing: 4, children: [
              if (s.isReadyStock)  _buildTag('Ready Stock',  const Color(0xFFEEF4FF), AppColors.linkBlue,      Icons.inventory_2_outlined),
              if (s.isEcoFriendly) _buildTag('Eco Friendly', const Color(0xFFEEF8EE), const Color(0xFF3A7D44), Icons.eco_outlined),
            ]),
            const SizedBox(height: 5),
            Text('Manufacturer . ${s.manufacturerYears} Years', style: const TextStyle(fontSize: 10, fontFamily: 'Crimson', color: Colors.black45)),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(vertical: 8), elevation: 0),
                onPressed: () {}, // TODO: POST /sample-requests
                child: const Text('Sample Request', style: TextStyle(color: Colors.white, fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 12)),
              ),
            ),
          ]),
        )),
      ]),
    );
  }

  Widget _buildTag(String label, Color bg, Color textColor, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 9, color: textColor), const SizedBox(width: 2), Text(label, style: TextStyle(fontSize: 9, fontFamily: 'Crimson', color: textColor, fontWeight: FontWeight.w700))]),
    );
  }

  // ── Floating Pill Nav Bar ──
  Widget _buildFloatingNavBar() {
    const icons = [Icons.home_outlined, Icons.search, Icons.chat_bubble_outline, Icons.tune];
    return Container(
      color: AppColors.lightBlue,
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(40),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 20, offset: const Offset(0, 4))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(icons.length, (i) {
            final selected = _selectedNavIndex == i;
            return GestureDetector(
              onTap: () => setState(() => _selectedNavIndex = i),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                child: Icon(icons[i], size: 26, color: selected ? AppColors.primaryBlue : AppColors.iconBlue),
              ),
            );
          }),
        ),
      ),
    );
  }
}