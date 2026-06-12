import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'services/auto_refresh_route_aware.dart';
import 'api/api_config.dart';
import 'constants/colors.dart';
import 'favorites_manager.dart';
import 'factory_view.dart';
import 'models/factory_listing_model.dart';
import 'services/safe_state_mixin.dart';

class AllFactoriesScreen extends StatefulWidget {
  static const routeName = '/all-factories';

  const AllFactoriesScreen({super.key});

  @override
  State<AllFactoriesScreen> createState() => _AllFactoriesScreenState();
}

class _AllFactoriesScreenState extends State<AllFactoriesScreen>
    with SafeStateMixin, AutoRefreshRouteAware {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _isLoading = true;
  bool _isLoadingSearch = false;
  bool _isSearching = false;
  bool _isLoadingMore = false;
  String _error = '';
  String _searchError = '';
  // Change these values to control how many cards load on first display
  // and how many are added when "Load more factories" is pressed.
  final int _initialLoadCount = 15;
  final int _loadMoreBatch = 10;
  int _currentIndex = 0;
  List<FactoryListingModel> _allFactories = [];
  List<FactoryListingModel> _visibleFactories = [];
  List<FactoryListingModel> _searchResults = [];

  bool get _hasMore => _currentIndex < _allFactories.length;

  @override
  void initState() {
    super.initState();
    FavoritesManager.instance.loadFavorites().then((_) {
      if (!mounted) return;
      safeSetState(() {});
    });
    _fetchFactories();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchFactories() async {
    if (!mounted) return;
    safeSetState(() {
      _isLoading = true;
      _error = '';
      _searchError = '';
      _isSearching = false;
      _searchResults = [];
    });

    try {
      final uri = apiUri(
        'factory/search-factories',
      ).replace(queryParameters: {'q': ''});
      final response = await http
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 20));
      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _allFactories = data
            .map((e) => FactoryListingModel.fromJson(e as Map<String, dynamic>))
            .toList();
        _allFactories.shuffle();
        _currentIndex = 0;
        _visibleFactories = _allFactories.take(_initialLoadCount).toList();
        _currentIndex = _visibleFactories.length;
        safeSetState(() {
          _isLoading = false;
        });
      } else {
        safeSetState(() {
          _error = 'Failed to load factories. Please try again.';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      safeSetState(() {
        _error = 'Connection error. Check your internet.';
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshFactories() async {
    await _fetchFactories();
  }

  Future<void> _performSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      if (!mounted) return;
      safeSetState(() {
        _isSearching = false;
        _isLoadingSearch = false;
        _searchResults = [];
        _searchError = '';
      });
      return;
    }

    safeSetState(() {
      _isSearching = true;
      _isLoadingSearch = true;
      _searchError = '';
    });

    try {
      final uri = apiUri(
        'factory/search-factories',
      ).replace(queryParameters: {'q': trimmed});
      final response = await http
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final results = data
            .map((e) => FactoryListingModel.fromJson(e as Map<String, dynamic>))
            .toList();
        safeSetState(() {
          _searchResults = results;
          _isLoadingSearch = false;
          _searchError = '';
        });
      } else {
        safeSetState(() {
          _searchError = 'Search failed. Please try again.';
          _isLoadingSearch = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      safeSetState(() {
        _searchError = 'Connection error. Check your internet.';
        _isLoadingSearch = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 450),
      () => _performSearch(value),
    );
  }

  void _clearSearch() {
    _searchController.clear();
    _debounce?.cancel();
    if (!mounted) return;
    safeSetState(() {
      _isSearching = false;
      _searchResults = [];
      _searchError = '';
      _isLoadingSearch = false;
    });
  }

  void _loadMore() {
    if (_isLoadingMore || !_hasMore) return;
    safeSetState(() {
      _isLoadingMore = true;
    });

    final nextIndex = _currentIndex + _loadMoreBatch;
    final nextItems = _allFactories.sublist(
      _currentIndex,
      nextIndex > _allFactories.length ? _allFactories.length : nextIndex,
    );

    safeSetState(() {
      _visibleFactories.addAll(nextItems);
      _currentIndex = _visibleFactories.length;
      _isLoadingMore = false;
    });
  }

  @override
  void refreshOnResume() => _refreshFactories();

  @override
  Widget build(BuildContext context) {
    final displayList = _isSearching ? _searchResults : _visibleFactories;
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        title: const Text(
          'Browse All Factories',
          style: TextStyle(
            fontFamily: 'Crimson',
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: AppColors.accentBeige,
          ),
        ),
iconTheme: const IconThemeData(color: AppColors.accentBeige),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: AppColors.primaryBlue.withOpacity(0.18),
                  ),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Search factories...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.primaryBlue,
                    ),
                    suffixIcon: _isSearching
                        ? GestureDetector(
                            onTap: _clearSearch,
                            child: const Icon(
                              Icons.close,
                              color: AppColors.primaryBlue,
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  style: const TextStyle(color: AppColors.navyBlue),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshFactories,
                child: _buildContent(displayList),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(List<FactoryListingModel> displayList) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      );
    }

    if (_error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 48, color: Colors.black38),
            const SizedBox(height: 12),
            Text(
              _error,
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
              onPressed: _fetchFactories,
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
      );
    }

    if (_isSearching) {
      if (_isLoadingSearch) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        );
      }
      if (_searchError.isNotEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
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
              ],
            ),
          ),
        );
      }
      if (displayList.isEmpty) {
        return const Center(
          child: Text(
            'No factories matched your search.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: 15,
              color: Colors.black54,
            ),
          ),
        );
      }
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _isSearching
                      ? '${displayList.length} result${displayList.length == 1 ? '' : 's'}'
                      : 'Showing ${displayList.length} factories',
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.navyBlue,
                  ),
                ),
              ),
              if (!_isSearching && _hasMore)
                Text(
                  'Randomized selection',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 13,
                    color: AppColors.primaryBlue.withOpacity(0.8),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GridView.builder(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              physics: const AlwaysScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 185 / 330,
              ),
              itemCount: displayList.length,
              itemBuilder: (context, index) =>
                  _buildListingCard(displayList[index]),
            ),
          ),
        ),
        if (!_isSearching && _hasMore)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _isLoadingMore ? null : _loadMore,
                child: _isLoadingMore
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Load more factories',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildListingCard(FactoryListingModel item) {
    final isFavorite = FavoritesManager.instance.isFavorite(item.id);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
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
                        width: double.infinity,
                        height: 145,
                        color: const Color(0xFFD4C4B0),
                        alignment: Alignment.center,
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
                          width: double.infinity,
                          height: 145,
                          color: const Color(0xFFD4C4B0),
                          alignment: Alignment.center,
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
                          width: double.infinity,
                          height: 145,
                          color: const Color(0xFFD4C4B0),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.image,
                            color: Colors.white54,
                            size: 40,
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
                    if (!mounted) return;
                    safeSetState(() {});
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: AppColors.accentBeige,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: 16,
                      color: isFavorite ? Colors.red : AppColors.navyBlue,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (item.rating > 0) ...[
                        Text(
                          item.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.star,
                          size: 12,
                          color: Color(0xFFB5451B),
                        ),
                      ] else ...[
                        const Text(
                          'No rating yet',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                      ],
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
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppColors.navyBlue,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 11,
                      color: AppColors.navyBlue,
                    ),
                  ),
                  const Spacer(),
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
                      onPressed: () => Navigator.pushNamed(
                        context,
                        FactoryViewScreen.routeName,
                        arguments: item,
                      ),
                      child: const Text(
                        'View',
                        style: TextStyle(
                          color: AppColors.accentBeige,
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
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
}