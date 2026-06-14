import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'constants/colors.dart';
import 'favorites_manager.dart';
import 'factory_view.dart';
import 'models/factory_listing_model.dart';
import 'services/safe_state_mixin.dart';

class FavoritesScreen extends StatefulWidget {
  static const routeName = '/favorites';

  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> with SafeStateMixin {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    FavoritesManager.instance.loadFavorites().whenComplete(() {
      if (!mounted) return;
      safeSetState(() {
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navyBlue,
      body: SafeArea(
        child: Column(
          children: [
            _buildCustomAppBar(context),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.lightBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(35),
                    topRight: Radius.circular(35),
                  ),
                ),
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryBlue,
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 25,
                        ),
                        child: ValueListenableBuilder<List<FactoryListingModel>>(
                          valueListenable:
                              FavoritesManager.instance.favoritesNotifier,
                          builder: (context, favorites, child) {
                            if (favorites.isEmpty) {
                              return Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(
                                      Icons.favorite_border,
                                      size: 64,
                                      color: Colors.black38,
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      'No favorite factories yet.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'Crimson',
                                        color: Colors.black54,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return GridView.builder(
                              itemCount: favorites.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                    childAspectRatio: 185 / 300,
                                  ),
                              itemBuilder: (context, index) {
                                final factory = favorites[index];
                                return _buildFavoriteCard(factory);
                              },
                            );
                          },
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoriteCard(FactoryListingModel factory) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          FactoryViewScreen.routeName,
          arguments: factory,
        ).then((_) => safeSetState(() {}));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderGray),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 10,
              offset: const Offset(0, 4),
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
                    top: Radius.circular(20),
                  ),
                  child: _buildFactoryImage(factory.imageUrl),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () async {
                      await FavoritesManager.instance.toggleFavorite(factory);
                      safeSetState(() {});
                    },
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        FavoritesManager.instance.isFavorite(factory.id)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 16,
                        color: FavoritesManager.instance.isFavorite(factory.id)
                            ? Colors.red
                            : Colors.black54,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      factory.factoryName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(
                        factory.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        softWrap: true,
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(
                                factory.rating > 0
                                    ? Icons.star
                                    : Icons.star_border,
                                color: factory.rating > 0
                                    ? const Color(0xFFFFC107)
                                    : Colors.black26,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  factory.rating > 0
                                      ? factory.rating.toStringAsFixed(1)
                                      : 'No rating yet',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Crimson',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    color: factory.rating > 0
                                        ? Colors.black87
                                        : Colors.black38,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (factory.isBestSeller)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryBlue,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Text(
                              'BestFactory',
                              style: TextStyle(
                                fontFamily: 'Crimson',
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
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

  Widget _buildFactoryImage(String imageUrl) {
    if (imageUrl.isEmpty) {
      return Container(
        width: double.infinity,
        height: 145,
        color: const Color(0xFFD4C4B0),
        alignment: Alignment.center,
        child: const Icon(Icons.image, color: Colors.white54, size: 40),
      );
    }

    if (imageUrl.startsWith('http')) {
      return Image.network(
        imageUrl,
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
        errorBuilder: (context, error, stackTrace) => Container(
          width: double.infinity,
          height: 145,
          color: const Color(0xFFD4C4B0),
          alignment: Alignment.center,
          child: const Icon(Icons.image, color: Colors.white54, size: 40),
        ),
      );
    }

    return Image.asset(
      imageUrl,
      height: 145,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        width: double.infinity,
        height: 145,
        color: const Color(0xFFD4C4B0),
        alignment: Alignment.center,
        child: const Icon(Icons.image, color: Colors.white54, size: 40),
      ),
    );
  }

  Widget _buildCustomAppBar(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      color: AppColors.navyBlue,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.accentBeige,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 18,
                  color: AppColors.navyBlue,
                ),
              ),
            ),
          ),
          const Text(
            'Favorites',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.accentBeige,
            ),
          ),
        ],
      ),
    );
  }
}
