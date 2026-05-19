import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shimmer/shimmer.dart';
import 'constants/colors.dart';
import 'favorites_manager.dart';
import 'models/factory_listing_model.dart';
import 'category_result.dart';
import 'settings_screen.dart';
import 'factory_view.dart';
import 'chat_list_screen.dart';
import 'api/api_config.dart';
import 'api/chat_api.dart';
import 'notification_bell.dart';
import 'profile_data_store.dart';
import 'services/chat_unread_notifier.dart';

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

const List<String> kCategoryNames = [
  'Fabric Materials',
  'Garment Accessories',
  'Footwear Materials',
  'Bag Materials',
  'Printing Supplies',
  'Home Materials',
  'Decor Materials',
  'Equipments',
  'Cosmetics',
  'Handmade Supplies',
  'Packaging',
  'Tools',
];

class BrandHomeScreen extends StatefulWidget {
  static const routeName = '/brand-home';
  const BrandHomeScreen({super.key});
  @override
  State<BrandHomeScreen> createState() => _BrandHomeScreenState();
}

class _BrandHomeScreenState extends State<BrandHomeScreen> {
  int _selectedNavIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  List<FactoryListingModel> _searchResults = [];
  bool _isSearching = false;
  bool _isLoadingSearch = false;
  String _searchError = '';
  Timer? _debounceTimer;
  Timer? _chatTimer;
  int _chatUnreadCount = 0;
  VoidCallback? _chatListener;

  List<FactoryListingModel> _recommendedFactories = [];
  List<FactoryListingModel> _topDeals = [];
  bool _isLoadingRecommended = true;
  bool _isLoadingTopDeals = true;
  String _recommendedError = '';
  String _topDealsError = '';

  // ── Filter state ──────────────────────────────────────────────
  String? _selectedCategory;

  // Filters recommended items based on the selected category
  // productCategories can be "Fabric Materials, Tools" so use contains
  List<FactoryListingModel> get _filteredRecommended {
    if (_selectedCategory == null) return _recommendedFactories;
    return _recommendedFactories
        .where(
          (f) => f.productCategories.toLowerCase().contains(
            _selectedCategory!.toLowerCase(),
          ),
        )
        .toList();
  }

  List<FactoryListingModel> get _filteredTopDeals {
    if (_selectedCategory == null) return _topDeals;
    return _topDeals
        .where(
          (f) => f.productCategories.toLowerCase().contains(
            _selectedCategory!.toLowerCase(),
          ),
        )
        .toList();
  }
  // ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    FavoritesManager.instance.loadFavorites().then((_) {
      if (!mounted) return;
      setState(() {});
    });
    _fetchRecommended();
    _fetchTopDeals();
    _refreshChatCount();
    _chatListener = () {
      if (!mounted) return;
      setState(
        () => _chatUnreadCount = ChatUnreadNotifier.instance.count.value,
      );
    };
    ChatUnreadNotifier.instance.count.addListener(_chatListener!);
    ChatUnreadNotifier.instance.refresh();
    _chatTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _refreshChatCount(),
    );
  }

  Future<void> _refreshChatCount() async {
    try {
      final token = UserProfileStore.instance.authToken;
      final count = await ChatApi.getTotalUnreadCount(token);
      if (mounted) {
        if (count > ChatUnreadNotifier.instance.count.value) {
          ChatUnreadNotifier.instance.count.value = count;
          setState(() => _chatUnreadCount = count);
        } else {
          setState(
            () => _chatUnreadCount = ChatUnreadNotifier.instance.count.value,
          );
        }
      }
    } catch (_) {}
  }

  Future<void> _fetchRecommended() async {
    setState(() {
      _isLoadingRecommended = true;
      _recommendedError = '';
    });
    try {
      final uri = apiUri('factory/recommended');
      final response = await http
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _recommendedFactories = data
              .map((e) => FactoryListingModel.fromJson(e))
              .toList();
          _isLoadingRecommended = false;
        });
        if (mounted) _prefetchFactoryImages(_recommendedFactories);
      } else {
        setState(() {
          _recommendedError = 'Failed to load recommended factories.';
          _isLoadingRecommended = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _recommendedError = 'Connection error. Check your internet.';
        _isLoadingRecommended = false;
      });
    }
  }

  Future<void> _fetchTopDeals() async {
    setState(() {
      _isLoadingTopDeals = true;
      _topDealsError = '';
    });
    try {
      final uri = apiUri('factory/top-deals');
      final response = await http
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _topDeals = data.map((e) => FactoryListingModel.fromJson(e)).toList();
          _isLoadingTopDeals = false;
        });
        if (mounted) _prefetchFactoryImages(_topDeals);
      } else {
        setState(() {
          _topDealsError = 'Failed to load top deals.';
          _isLoadingTopDeals = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _topDealsError = 'Connection error. Check your internet.';
        _isLoadingTopDeals = false;
      });
    }
  }

  Future<void> _refreshBrandHomeData() async {
    await Future.wait([_fetchRecommended(), _fetchTopDeals()]);
  }

  Future<void> _prefetchFactoryImages(List<FactoryListingModel> items) async {
    // Prefetch a small number of images to improve perceived load time.
    if (!mounted) return;
    final urls = items
        .where((e) => e.imageUrl.isNotEmpty && e.imageUrl.startsWith('http'))
        .map((e) => e.imageUrl)
        .take(6)
        .toList();
    for (final url in urls) {
      try {
        await precacheImage(NetworkImage(url), context);
      } catch (_) {
        // ignore failures
      }
    }
  }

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

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
        _searchError = '';
        _isLoadingSearch = false;
      });
      return;
    }
    setState(() {
      _isSearching = true;
      _isLoadingSearch = true;
      _searchError = '';
    });
    try {
      final uri = apiUri(
        'factory/search-factories',
      ).replace(queryParameters: {'q': query.trim()});
      final response = await http
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final all = data.map((e) => FactoryListingModel.fromJson(e)).toList();

        // ✅ If a category filter is selected, filter results by it
        final filtered = _selectedCategory == null
            ? all
            : all
                  .where(
                    (f) => f.productCategories.toLowerCase().contains(
                      _selectedCategory!.toLowerCase(),
                    ),
                  )
                  .toList();

        setState(() {
          _searchResults = filtered;
          _isLoadingSearch = false;
          _searchError = '';
        });
        if (mounted) _prefetchFactoryImages(_searchResults);
      } else {
        setState(() {
          _searchError = 'Search failed. Please try again.';
          _isLoadingSearch = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _searchError = 'Connection error. Check your internet.';
        _isLoadingSearch = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(
      const Duration(milliseconds: 500),
      () => _performSearch(value),
    );
  }

  void _clearSearch() {
    _searchController.clear();
    _debounceTimer?.cancel();
    setState(() {
      _isSearching = false;
      _searchResults = [];
      _searchError = '';
      _isLoadingSearch = false;
    });
  }

  // ── Filter sheet ──────────────────────────────────────────────
  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Filter by Category',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                      color: Colors.black87,
                    ),
                  ),
                  const Spacer(),
                  // Clear All button when a category is filtered
                  if (_selectedCategory != null)
                    GestureDetector(
                      onTap: () {
                        setModalState(() {});
                        setState(() => _selectedCategory = null);
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Clear All',
                          style: TextStyle(
                            fontFamily: 'Crimson',
                            fontSize: 13,
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 2.5,
                  ),
                  itemCount: kCategoryNames.length,
                  itemBuilder: (_, i) {
                    final isSelected = _selectedCategory == kCategoryNames[i];
                    return GestureDetector(
                      onTap: () {
                        // If the same category is tapped again → clear
                        final newVal = isSelected ? null : kCategoryNames[i];
                        setModalState(() {});
                        setState(() => _selectedCategory = newVal);
                        Navigator.pop(context);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryBlue
                              : AppColors.lightBlue,
                          borderRadius: BorderRadius.circular(12),
                          border: isSelected
                              ? Border.all(
                                  color: AppColors.primaryBlue,
                                  width: 2,
                                )
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          kCategoryNames[i],
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Crimson',
                            fontSize: 11,
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  // ─────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    _chatTimer?.cancel();
    if (_chatListener != null) {
      ChatUnreadNotifier.instance.count.removeListener(_chatListener!);
    }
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
                    child: RefreshIndicator(
                      onRefresh: _refreshBrandHomeData,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 140),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 14),
                            _buildSearchBar(),
                            // ── Active filter chip ──────────────
                            if (_selectedCategory != null && !_isSearching) ...[
                              const SizedBox(height: 10),
                              _buildActiveFilterChip(),
                            ],
                            // ───────────────────────────────────
                            const SizedBox(height: 18),
                            if (_isSearching) ...[
                              _buildSearchResultsSection(),
                            ] else ...[
                              _buildPromoBanner(),
                              const SizedBox(height: 20),
                              _buildCategoriesSection(),
                              const SizedBox(height: 20),
                              // ── Section header changes if there is a filter ──
                              _buildSectionHeader(
                                _selectedCategory != null
                                    ? 'Recommend For You  ·  $_selectedCategory'
                                    : 'Recommend For You',
                              ),
                              const SizedBox(height: 12),
                              _buildHorizontalCardsOrState(
                                isLoading: _isLoadingRecommended,
                                error: _recommendedError,
                                // ← Filtering happens here
                                list: _filteredRecommended,
                                onRetry: _fetchRecommended,
                                emptyMessage: _selectedCategory != null
                                    ? 'No recommended factories for "$_selectedCategory".'
                                    : 'No factories found.',
                              ),
                              const SizedBox(height: 20),
                              _buildSectionHeader(
                                _selectedCategory != null
                                    ? 'Top Deals  ·  $_selectedCategory'
                                    : 'Top deals',
                              ),
                              const SizedBox(height: 12),
                              _buildHorizontalCardsOrState(
                                isLoading: _isLoadingTopDeals,
                                error: _topDealsError,
                                // ← Filtering happens here
                                list: _filteredTopDeals,
                                onRetry: _fetchTopDeals,
                                emptyMessage: _selectedCategory != null
                                    ? 'No top deals for "$_selectedCategory".'
                                    : 'No factories found.',
                              ),
                            ],
                          ],
                        ),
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

  // ── Active filter chip under the search bar ────────────────────
  Widget _buildActiveFilterChip() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primaryBlue.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.filter_alt_rounded,
                  size: 14,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 5),
                Text(
                  _selectedCategory!,
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 13,
                    color: AppColors.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() => _selectedCategory = null),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 15,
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
  // ─────────────────────────────────────────────────────────────

  Widget _buildHorizontalCardsOrState({
    required bool isLoading,
    required String error,
    required List<FactoryListingModel> list,
    required VoidCallback onRetry,
    String emptyMessage = 'No factories found.',
  }) {
    if (isLoading) {
      return const SizedBox(
        height: 300,
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        ),
      );
    }
    if (error.isNotEmpty) {
      return SizedBox(
        height: 300,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                size: 40,
                color: Colors.black38,
              ),
              const SizedBox(height: 8),
              Text(
                error,
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onRetry,
                child: const Text(
                  'Retry',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (list.isEmpty) {
      return SizedBox(
        height: 300,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.search_off_rounded,
                size: 40,
                color: Colors.black38,
              ),
              const SizedBox(height: 8),
              Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 15,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return _buildHorizontalCards(list);
  }

  Widget _buildSearchResultsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isLoadingSearch
                          ? 'Searching...'
                          : _searchError.isNotEmpty
                          ? 'Error'
                          : '${_searchResults.length} result${_searchResults.length != 1 ? 's' : ''} found',
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                        color: Colors.black87,
                      ),
                    ),
                    // ✅ Shows the user that the search is limited to a specific category
                    if (_selectedCategory != null)
                      Text(
                        'in "$_selectedCategory"',
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontSize: 13,
                          color: AppColors.primaryBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                GestureDetector(
                  onTap: _clearSearch,
                  child: const Text(
                    'Clear',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 14,
                      color: AppColors.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_isLoadingSearch)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: CircularProgressIndicator(color: AppColors.primaryBlue),
              ),
            )
          else if (_searchError.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 48,
                      color: Colors.black38,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _searchError,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 15,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => _performSearch(_searchController.text),
                      child: const Text(
                        'Retry',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else if (_searchResults.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 48,
                      color: Colors.black38,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No factories found.\nTry a different keyword.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 15,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 185 / 300,
              ),
              itemCount: _searchResults.length,
              itemBuilder: (_, i) => _buildListingCard(_searchResults, i),
            ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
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
          const NotificationBellWidget(),
        ],
      ),
    );
  }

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
                decoration: InputDecoration(
                  hintText: 'Search here',
                  hintStyle: const TextStyle(
                    color: AppColors.labelGray,
                    fontSize: 15,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.labelGray,
                  ),
                  suffixIcon: _isSearching
                      ? GestureDetector(
                          onTap: _clearSearch,
                          child: const Icon(
                            Icons.close,
                            color: AppColors.labelGray,
                            size: 20,
                          ),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onChanged: _onSearchChanged,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // ── Filter button with active indicator ────────────────
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  // A slightly darker color when a filter is active
                  color: _selectedCategory != null
                      ? AppColors.primaryBlue.withValues(alpha: 0.75)
                      : AppColors.primaryBlue,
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
                  onPressed: _openFilterSheet,
                ),
              ),
              // Orange dot indicator when a category is filtered
              if (_selectedCategory != null)
                Positioned(
                  right: 1,
                  top: 1,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.amber.shade600,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          // ─────────────────────────────────────────────────────
        ],
      ),
    );
  }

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
                      onTap: () {},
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
          final isActive = _selectedCategory == cat.name;
          return GestureDetector(
            // The category icons in the home still navigate to CategoryResultsScreen
            onTap: () => Navigator.pushNamed(
              context,
              CategoryResultsScreen.routeName,
              arguments: cat.name,
            ),
            child: SizedBox(
              width: 86,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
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
                              color: AppColors.primaryBlue.withValues(
                                alpha: 0.2,
                              ),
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
                      // highlight if this is the filtered category
                      if (isActive)
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              color: AppColors.primaryBlue.withValues(
                                alpha: 0.3,
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    cat.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 10,
                      color: isActive ? AppColors.primaryBlue : Colors.black87,
                      fontWeight: isActive
                          ? FontWeight.w700
                          : FontWeight.normal,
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
    final isFavorite = FavoritesManager.instance.isFavorite(item.id);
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
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Shimmer.fromColors(
                            baseColor: const Color(0xFFE7E3DC),
                            highlightColor: const Color(0xFFF5F2EC),
                            child: Container(
                              height: 145,
                              width: double.infinity,
                              color: const Color(0xFFD4C4B0),
                            ),
                          );
                        },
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
                  onTap: () async {
                    await FavoritesManager.instance.toggleFavorite(item);
                    setState(() {});
                  },
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: 16,
                      color: isFavorite ? Colors.red : Colors.black54,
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
                      onPressed: () => Navigator.pushNamed(
                        context,
                        FactoryViewScreen.routeName,
                        arguments: item,
                      ),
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

  Future<void> _handleNavTap(int index) async {
    setState(() => _selectedNavIndex = index);
    if (index == 2) {
      await Navigator.pushNamed(context, ChatListScreen.routeName);
      if (!mounted) return;
      setState(() => _selectedNavIndex = 0);
      _refreshChatCount();
      return;
    }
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
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ColorFiltered(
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
                                if (i == 2 && _chatUnreadCount > 0)
                                  Positioned(
                                    right: -8,
                                    top: -8,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 16,
                                        minHeight: 16,
                                      ),
                                      child: Text(
                                        '$_chatUnreadCount',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                              ],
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
