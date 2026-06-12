import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shimmer/shimmer.dart';
import 'constants/colors.dart';
import 'favorites_manager.dart';
import 'models/factory_listing_model.dart';
import 'models/review_model.dart';
import 'chat_conversation_screen.dart';
import 'api/chat_api.dart';
import 'api/factory_api.dart';
import 'api/review_api.dart';
import 'api/factory_product_api.dart';
import 'profile_data_store.dart';
import 'api/sample_request_api.dart';
import 'api/api_config.dart';
import 'services/safe_state_mixin.dart';
import 'factory_products_screen.dart';
import 'privacy_security_screen.dart';

class FactoryViewScreen extends StatefulWidget {
  final List<FactoryProductOption> factoryProducts;
  static const routeName = '/factory-view';
  final FactoryListingModel factory;

  const FactoryViewScreen({
    super.key,
    required this.factory,
    required this.factoryProducts,
  });

  @override
  State<FactoryViewScreen> createState() => _FactoryViewScreenState();
}

class _FactoryViewScreenState extends State<FactoryViewScreen>
    with SafeStateMixin {
  int _activeTab = 0;
  FactoryDetailModel? _details;
  List<ReviewModel> _reviews = [];
  List<FactoryProductOption> _factoryProducts = [];
  bool _isLoadingDetails = true;
  bool _isLoadingReviews = true;
  bool _isLoadingProducts = true;
  double _averageRating = 0.0;
  int _totalReviews = 0;

  List<String> _mediaUrls = [];

  @override
  void initState() {
    super.initState();
    _factoryProducts = widget.factoryProducts;
    _loadData();
  }

  Future<void> _loadData() async {
    await FavoritesManager.instance.loadFavorites();
    final token = UserProfileStore.instance.authToken;

    final detailsFuture = FactoryApi.fetchFactoryDetails(
      widget.factory.id,
      token,
    );
    final productsFuture = FactoryProductApi.fetchFactoryProducts(
      widget.factory.id,
      token,
    );
    final reviewsFuture = FactoryApi.fetchFactoryReviews(
      widget.factory.id,
      token,
    );

    try {
      final details = await detailsFuture;
      if (mounted) {
        safeSetState(() {
          _details = details;
          _mediaUrls = details?.mediaUrls ?? [];
          _isLoadingDetails = false;
        });
      }
    } catch (e) {
      if (mounted) safeSetState(() => _isLoadingDetails = false);
    }

    try {
      final products = await productsFuture;
      if (mounted) {
        safeSetState(() {
          _factoryProducts = products;
          _isLoadingProducts = false;
        });
      }
    } catch (e) {
      if (mounted) safeSetState(() => _isLoadingProducts = false);
    }

    try {
      final reviews = await reviewsFuture;
      if (mounted) {
        double avgRating = 0.0;
        if (reviews.isNotEmpty) {
          final totalRating = reviews.fold<double>(
            0.0,
            (sum, review) => sum + review.rating,
          );
          avgRating = totalRating / reviews.length;
        }
        safeSetState(() {
          _reviews = reviews;
          _totalReviews = reviews.length;
          _averageRating = avgRating;
          _isLoadingReviews = false;
        });
      }
    } catch (e) {
      if (mounted) safeSetState(() => _isLoadingReviews = false);
    }
  }

  // ── Request Sample Dialog ────────────────────────────────────────────────────
  Future<void> _showRequestSampleDialog() async {
    final parentContext = context;
    final notesController = TextEditingController();
    FactoryProductOption? selectedOption;
    String? selectedSize;
    String? selectedColor;

    if (_factoryProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This factory has no products available for sampling.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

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
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<FactoryProductOption>(
                value: selectedOption,
                decoration: InputDecoration(
                  labelText: 'Choose product',
                  filled: true,
                  fillColor: AppColors.lightBackground.withAlpha(100),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: _factoryProducts
                    .map(
                      (product) => DropdownMenuItem(
                        value: product,
                        child: Text(
                          '${product.productName} • ${product.unit}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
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
                    filled: true,
                    fillColor: AppColors.lightBackground.withAlpha(100),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: selectedOption!.availableSizes
                      .map(
                        (size) => DropdownMenuItem(
                          value: size,
                          child: Text(
                            size,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setModalState(() {
                    selectedSize = value;
                  }),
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
                    filled: true,
                    fillColor: AppColors.lightBackground.withAlpha(100),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: selectedOption!.availableColors
                      .map(
                        (color) => DropdownMenuItem(
                          value: color,
                          child: Text(
                            color,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setModalState(() => selectedColor = value),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Additional notes (optional)',
                  hintStyle: const TextStyle(fontFamily: 'Crimson'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.primaryBlue),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: selectedOption == null
                      ? null
                      : () async {
                          try {
                            final token =
                                UserProfileStore.instance.authToken ?? '';
                            final productOption = {
                              ...selectedOption!.toJson(),
                              if (selectedSize != null)
                                'selectedSize': selectedSize,
                              if (selectedColor != null)
                                'selectedColor': selectedColor,
                            };
                            await SampleRequestApi.createRequest(
                              factoryId: widget.factory.id,
                              productName: selectedOption!.productName,
                              quantity: 1,
                              notes: notesController.text.trim(),
                              productOption: productOption,
                              token: token,
                            );
                            Navigator.pop(context);
                            ScaffoldMessenger.of(parentContext).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Sample request sent successfully!',
                                ),
                                backgroundColor: AppColors.primaryBlue,
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Failed to send request'),
                              ),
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

  // ── Make Order Dialog ────────────────────────────────────────────────────────
  Future<void> _showMakeOrderDialog() async {
    if (_factoryProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This factory has no products available for orders.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => CreateOrderSheet(
        factoryId: widget.factory.id,
        productName: _factoryProducts.first.productName,
        factoryProducts: _factoryProducts,
      ),
    );
  }

  // ── Add/Edit Review Dialog ─────────────────────────────────────────────────
  Future<void> _showAddReviewDialog() async {
    await _showReviewDialog();
  }

  Future<void> _showReviewDialog({ReviewModel? review}) async {
    double rating = review?.rating ?? 5;
    final commentController = TextEditingController(
      text: review?.comment ?? '',
    );
    final isEdit = review != null;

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
              Text(
                isEdit ? 'Edit Review' : 'Add Review',
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  const starWidth = 40.0;
                  const starCount = 5;
                  final totalStarWidth = starWidth * starCount;

                  void updateRating(double dx) {
                    final value = (dx / totalStarWidth).clamp(0.0, 1.0);
                    double rawRating = 1 + value * 4;
                    rawRating = rawRating.clamp(1.0, 5.0);
                    final halfStep = (rawRating * 2).round() / 2;
                    setModalState(() => rating = halfStep);
                  }

                  return Row(
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (details) =>
                            updateRating(details.localPosition.dx),
                        onHorizontalDragUpdate: (details) =>
                            updateRating(details.localPosition.dx),
                        child: SizedBox(
                          width: totalStarWidth,
                          height: 40,
                          child: Row(
                            children: List.generate(starCount, (i) {
                              final icon = (i + 1) <= rating
                                  ? Icons.star
                                  : (i + 0.5) <= rating
                                  ? Icons.star_half
                                  : Icons.star_border;
                              return SizedBox(
                                width: starWidth,
                                child: Icon(
                                  icon,
                                  color: const Color(0xFFFFC107),
                                  size: 32,
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        '${rating.toStringAsFixed(1)} / 5',
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: commentController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Write your review (optional)...',
                  hintStyle: const TextStyle(fontFamily: 'Crimson'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.primaryBlue),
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
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    try {
                      final token = UserProfileStore.instance.authToken ?? '';
                      final commentText = commentController.text.trim();
                      if (review != null) {
                        await ReviewApi.updateReview(
                          reviewId: review.id,
                          rating: rating,
                          comment: commentText.isEmpty ? ' ' : commentText,
                          token: token,
                        );
                      } else {
                        final userName =
                            UserProfileStore.instance.userName ?? 'Anonymous';
                        await ReviewApi.submitReview(
                          factoryId: widget.factory.id,
                          rating: rating,
                          comment: commentText.isEmpty ? ' ' : commentText,
                          userName: userName,
                          token: token,
                        );
                      }
                      if (!mounted) return;
                      Navigator.pop(context);
                      await _loadData();
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isEdit
                                ? 'Failed to update review'
                                : 'Failed to submit review',
                          ),
                        ),
                      );
                    }
                  },
                  child: Text(
                    isEdit ? 'Save changes' : 'Submit',
                    style: const TextStyle(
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

  // ── Helpers ──────────────────────────────────────────────────────────────────
  List<String> get _capabilities {
    if (_details != null) return _details!.capabilities;
    final caps = <String>{};
    if (widget.factory.productCategories.isNotEmpty) {
      caps.add(widget.factory.productCategories);
    }
    caps.add('Quality Control');
    caps.add('Export Ready');
    if (widget.factory.productionCapacity.isNotEmpty) caps.add('Bulk Orders');
    return caps.toList();
  }

  List<String> get _certifications {
    if (_details != null) return _details!.certifications;
    if (widget.factory.certifications.isNotEmpty) {
      return [widget.factory.certifications];
    }
    return ['Verification pending'];
  }

  // ── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildCover(context),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(color: Color(0xFFF5F0E8)),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _buildActionRow(),
                    //                     const SizedBox(height: 20),
                    //                     Padding(
                    //   padding: const EdgeInsets.symmetric(horizontal: 20),
                    //   child: SizedBox(
                    //     width: double.infinity,
                    //     child: OutlinedButton.icon(
                    //       style: OutlinedButton.styleFrom(
                    //         side: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                    //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    //         padding: const EdgeInsets.symmetric(vertical: 13),
                    //         backgroundColor: Colors.white,
                    //       ),
                    //       onPressed: () {
                    //         Navigator.push(
                    //           context,
                    //           MaterialPageRoute(
                    //             builder: (_) => FactoryProductsScreen(
                    //               factoryId: widget.factory.id,
                    //               factoryName: _details?.name ?? widget.factory.factoryName,
                    //               initialProducts: _factoryProducts,
                    //             ),
                    //           ),
                    //         );
                    //       },
                    //       icon: const Icon(Icons.grid_view_rounded, color: AppColors.primaryBlue, size: 18),
                    //       label: const Text(
                    //         'View All Products',
                    //         style: TextStyle(
                    //           color: AppColors.primaryBlue,
                    //           fontFamily: 'Crimson',
                    //           fontWeight: FontWeight.w700,
                    //           fontSize: 14,
                    //         ),
                    //       ),
                    //     ),
                    //   ),
                    // ),
                    _buildTabSwitcher(),
                    const SizedBox(height: 16),
                    Expanded(child: _buildTabContent()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCover(BuildContext context) {
    return SizedBox(
      height: 230,
      width: double.infinity,
      child: Stack(
        children: [
          SizedBox(
            height: 230,
            width: double.infinity,
            child: (_details?.imageUrl.isNotEmpty ?? false)
                ? _details!.imageUrl.startsWith('http')
                      ? Image.network(_details!.imageUrl, fit: BoxFit.cover)
                      : Image.asset(_details!.imageUrl, fit: BoxFit.cover)
                : widget.factory.imageUrl.isEmpty
                ? Container(color: AppColors.primaryBlue)
                : widget.factory.imageUrl.startsWith('http')
                ? Image.network(widget.factory.imageUrl, fit: BoxFit.cover)
                : Image.asset(widget.factory.imageUrl, fit: BoxFit.cover),
          ),
          // Blur backdrop filter
          SizedBox(
            height: 230,
            width: double.infinity,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 1.5, sigmaY: 1.5),
              child: Container(color: Colors.transparent),
            ),
          ),
          // Gradient overlay
          Container(
            height: 230,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.50),
                  Colors.black.withValues(alpha: 0.24),
                ],
              ),
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.35),
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
                iconSize: 18,
                padding: EdgeInsets.zero,
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _details?.name ?? widget.factory.factoryName,
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    color: AppColors.accentBeige,
                    fontWeight: FontWeight.w800,
                    fontSize: 28,
                    shadows: [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            ((_totalReviews > 0
                                        ? _averageRating
                                        : _details?.rating) ??
                                    widget.factory.rating)
                                .toStringAsFixed(1),
                            style: const TextStyle(
                              color: AppColors.accentBeige,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.star,
                            size: 14,
                            color: Color(0xFFFFC107),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Verified Supplier',
                        style: TextStyle(
                          color: AppColors.accentBeige,
                          fontSize: 12,
                          fontFamily: 'Crimson',
                        ),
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

Widget _buildActionRow() {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                icon: Icons.chat_bubble,
                label: 'Chat with factory',
                color: AppColors.primaryBlue,
                onPressed: () {
                  final myId = UserProfileStore.instance.userId ?? '';
                  final conversation = ChatApi.startConversationLocally(
                    myId: myId,
                    otherId: widget.factory.userId,
                    otherName: _details?.name ?? widget.factory.factoryName,
                    otherImageUrl: _details?.imageUrl ?? widget.factory.imageUrl,
                  );
                  Navigator.pushNamed(
                    context,
                    ChatConversationScreen.routeName,
                    arguments: conversation,
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                icon: Icons.grid_view_rounded,
                label: 'View Products',
                color: AppColors.buttonBlue,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FactoryProductsScreen(
                        factoryId: widget.factory.id,
                        factoryName: _details?.name ?? widget.factory.factoryName,
                        initialProducts: _factoryProducts,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                icon: Icons.shopping_cart,
                label: 'Place an order',
                color: AppColors.buttonBlue,
                onPressed: _showMakeOrderDialog,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.lightBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: IconButton(
                icon: Icon(
                  FavoritesManager.instance.isFavorite(widget.factory.id)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: FavoritesManager.instance.isFavorite(widget.factory.id)
                      ? Colors.red
                      : AppColors.navyBlue,
                ),
                onPressed: () async {
                  await FavoritesManager.instance.toggleFavorite(widget.factory);
                  safeSetState(() {});
                },
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F0),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.withOpacity(0.25)),
              ),
              child: IconButton(
                tooltip: 'Report',
                icon: const Icon(Icons.flag_outlined, color: Colors.red, size: 20),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PrivacySecurityScreen(),
                    settings: const RouteSettings(
                      arguments: {'openReport': true},
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
      ],
    ),
  );
}


  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(vertical: 14),
        elevation: 0,
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: AppColors.accentBeige),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.accentBeige,
              fontSize: 13,
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.primaryBlue,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primaryBlue.withValues(alpha: 0.8),
          ),
        ),
        child: Row(
          children: [_buildTabItem('Details', 0), _buildTabItem('Reviews', 1)],
        ),
      ),
    );
  }

  Widget _buildTabItem(String label, int index) {
    final isActive = _activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => safeSetState(() => _activeTab = index),
        child: Container(
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? AppColors.accentBeige : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: isActive ? AppColors.primaryBlue : AppColors.accentBeige,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: _activeTab == 0 ? _buildDetailsTab() : _buildReviewsTab(),
    );
  }

  Widget _buildDetailsTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isLoadingDetails) ...[
            Shimmer.fromColors(
              baseColor: const Color(0xFFE7E3DC),
              highlightColor: const Color(0xFFF5F2EC),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.lightBackground.withAlpha(100),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 18,
                      width: 140,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(180),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 14,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(150),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 14,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(150),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 16,
                      width: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(150),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ] else ...[
            const Text(
              'About factory',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _details?.description ?? widget.factory.description,
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontSize: 14,
                height: 1.6,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
          ],

          if (_mediaUrls.isNotEmpty) ...[
            const Text(
              'Factory Photos & Videos',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(height: 12),
            _buildMediaGallery(),
            const SizedBox(height: 20),
          ],

          // const Text(
          //   'Capabilities',
          //   style: TextStyle(
          //     fontFamily: 'Crimson',
          //     fontWeight: FontWeight.w700,
          //     fontSize: 16,
          //     color: AppColors.primaryBlue,
          //   ),
          // ),
          // const SizedBox(height: 12),
          // Wrap(
          //   spacing: 10,
          //   runSpacing: 10,
          //   children: _capabilities
          //       .map((cap) => _buildTag(cap, _getIconForCapability(cap)))
          //       .toList(),
          // ),
          // const SizedBox(height: 20),

          //  if (_isLoadingProducts) ...[
          //     const Text(
          //       'Available products',
          //       style: TextStyle(
          //         fontFamily: 'Crimson',
          //         fontWeight: FontWeight.w700,
          //         fontSize: 16,
          //         color: AppColors.primaryBlue,
          //       ),
          //     ),
          //     const SizedBox(height: 12),
          //     _buildLoadingProductPlaceholder(),
          //     const SizedBox(height: 20),
          //   ] else if (_factoryProducts.isNotEmpty) ...[
          //     const Text(
          //       'Available products',
          //       style: TextStyle(
          //         fontFamily: 'Crimson',
          //         fontWeight: FontWeight.w700,
          //         fontSize: 16,
          //         color: AppColors.primaryBlue,
          //       ),
          //     ),
          //     const SizedBox(height: 12),
          //     Column(
          //       children: _factoryProducts
          //           .map((product) => _buildProductOptionCard(product))
          //           .toList(),
          //     ),
          //     const SizedBox(height: 20),
          //   ],
          const Text(
            'Factory details',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppColors.primaryBlue,
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailRow(
            Icons.location_on,
            'Location',
            _details?.location ?? widget.factory.location,
          ),
          const SizedBox(height: 10),
          _buildDetailRow(
            Icons.shield,
            'Certifications',
            _certifications.isNotEmpty
                ? _certifications.join(', ')
                : 'Verification pending',
          ),
          const SizedBox(height: 10),
          _buildDetailRow(
            Icons.check_circle,
            'Verification',
            _details?.verificationStatus ??
                'Verified supplier on FactoryBridge',
          ),
          if (widget.factory.productionCapacity.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildDetailRow(
              Icons.inventory_2,
              'Production Capacity',
              widget.factory.productionCapacity,
            ),
          ],
          if (widget.factory.machinery.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildDetailRow(
              Icons.construction,
              'Machinery',
              widget.factory.machinery,
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildMediaGallery() {
    return SizedBox(
      height: 160,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _mediaUrls.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final url = _mediaUrls[index];
          final isVideo =
              url.contains('.mp4') ||
              url.contains('.mov') ||
              url.contains('.avi') ||
              url.contains('video');

          return GestureDetector(
            onTap: () => _showMediaFullscreen(index),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                children: [
                  isVideo
                      ? Container(
                          width: 160,
                          height: 160,
                          color: Colors.black87,
                          child: const Icon(
                            Icons.play_circle_fill,
                            color: Colors.white,
                            size: 48,
                          ),
                        )
                      : Image.network(
                          url,
                          width: 160,
                          height: 160,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              width: 160,
                              height: 160,
                              color: AppColors.lightBackground,
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primaryBlue,
                                  strokeWidth: 2,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (_, __, ___) => Container(
                            width: 160,
                            height: 160,
                            color: AppColors.lightBackground,
                            child: const Icon(
                              Icons.broken_image,
                              color: AppColors.primaryBlue,
                              size: 32,
                            ),
                          ),
                        ),
                  if (isVideo)
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Video',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontFamily: 'Crimson',
                          ),
                        ),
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

  void _showMediaFullscreen(int initialIndex) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            PageView.builder(
              itemCount: _mediaUrls.length,
              controller: PageController(initialPage: initialIndex),
              itemBuilder: (context, index) {
                final url = _mediaUrls[index];
                final isVideo =
                    url.contains('.mp4') ||
                    url.contains('.mov') ||
                    url.contains('.avi') ||
                    url.contains('video');
                return Center(
                  child: isVideo
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.play_circle_fill,
                              color: Colors.white,
                              size: 80,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Video preview not available',
                              style: TextStyle(
                                color: Colors.white70,
                                fontFamily: 'Crimson',
                                fontSize: 14,
                              ),
                            ),
                          ],
                        )
                      : InteractiveViewer(
                          child: Image.network(url, fit: BoxFit.contain),
                        ),
                );
              },
            ),
            Positioned(
              top: 40,
              right: 20,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(8),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductOptionCard(FactoryProductOption product) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightBackground.withAlpha(100),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.productName,
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${product.price} • ${product.unit}',
            style: const TextStyle(
              fontFamily: 'Crimson',
              color: Colors.black54,
              fontSize: 13,
            ),
          ),
          if (product.minimumOrder.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Minimum order: ${product.minimumOrder}',
              style: const TextStyle(
                fontFamily: 'Crimson',
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
          ],
          if (product.availableColors.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: product.availableColors
                  .map(
                    (color) => Chip(
                      label: Text(color),
                      backgroundColor: AppColors.buttonBlue.withAlpha(20),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (product.details.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              product.details,
              style: const TextStyle(
                fontFamily: 'Crimson',
                color: Colors.black87,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingProductPlaceholder() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE7E3DC),
      highlightColor: const Color(0xFFF5F2EC),
      child: Column(
        children: List.generate(
          2,
          (_) => Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.lightBackground.withAlpha(70),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 18,
                  width: 180,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(150),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 14,
                  width: 120,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(120),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 30,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(100),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getIconForCapability(String capability) {
    final lower = capability.toLowerCase();
    if (lower.contains('production') || lower.contains('manufacturing')) {
      return Icons.factory;
    } else if (lower.contains('quality')) {
      return Icons.verified;
    } else if (lower.contains('export')) {
      return Icons.public;
    } else if (lower.contains('bulk') || lower.contains('order')) {
      return Icons.inventory;
    }
    return Icons.check_circle;
  }

  bool _canDeleteReview(ReviewModel review) {
    final myId = UserProfileStore.instance.userId;
    return myId != null &&
        myId.isNotEmpty &&
        review.userId.isNotEmpty &&
        review.userId == myId;
  }

  bool _canEditReview(ReviewModel review) {
    final myId = UserProfileStore.instance.userId;
    print('myId: $myId');
    print('review.userId: ${review.userId}');
    return myId != null &&
        myId.isNotEmpty &&
        review.userId.isNotEmpty &&
        review.userId == myId;
  }

  Future<void> _deleteReview(String reviewId) async {
    final token = UserProfileStore.instance.authToken ?? '';
    try {
      await ReviewApi.deleteReview(reviewId: reviewId, token: token);
      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Review deleted successfully'),
            backgroundColor: AppColors.primaryBlue,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete review: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildReviewsTab() {
    if (_isLoadingReviews) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        ),
      );
    }

    return Column(
      children: [
        if (_totalReviews > 0)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightBackground,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.borderGray.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _averageRating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontFamily: 'Crimson',
                              fontWeight: FontWeight.w700,
                              fontSize: 28,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              ...List.generate(
                                5,
                                (i) => Icon(
                                  i < _averageRating.floor()
                                      ? Icons.star
                                      : (i < _averageRating
                                            ? Icons.star_half
                                            : Icons.star_border),
                                  color: const Color(0xFFFFC107),
                                  size: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Based on $_totalReviews ${_totalReviews == 1 ? 'review' : 'reviews'}',
                            style: const TextStyle(
                              fontFamily: 'Crimson',
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
              elevation: 0,
            ),
            onPressed: _showAddReviewDialog,
            icon: const Icon(Icons.rate_review, color: AppColors.accentBeige),
            label: const Text(
              'Add Review',
              style: TextStyle(
                color: AppColors.accentBeige,
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_reviews.isEmpty)
          const Expanded(
            child: Center(
              child: Text(
                'No reviews yet',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              itemCount: _reviews.length,
              itemBuilder: (context, index) {
                final review = _reviews[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.lightBackground,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.borderGray.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              review.userName,
                              style: const TextStyle(
                                fontFamily: 'Crimson',
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          if (_canEditReview(review)) ...[
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 20,
                                minHeight: 20,
                              ),
                              splashRadius: 18,
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: AppColors.primaryBlue,
                                size: 20,
                              ),
                              onPressed: () async {
                                await _showReviewDialog(review: review);
                              },
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 20,
                                minHeight: 20,
                              ),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                                size: 20,
                              ),
                              onPressed: () async {
                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Delete review'),
                                    content: const Text(
                                      'Are you sure you want to delete this review? This cannot be undone.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirmed == true) {
                                  await _deleteReview(review.id);
                                }
                              },
                            ),
                          ],
                          Text(
                            review.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontFamily: 'Crimson',
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.star,
                            color: Color(0xFFFFC107),
                            size: 16,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (review.comment.trim().isNotEmpty)
                        Text(
                          review.comment.trim(),
                          style: const TextStyle(
                            fontFamily: 'Crimson',
                            fontSize: 13,
                            height: 1.6,
                            color: Colors.black87,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildTag(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.lightBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primaryBlue),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontSize: 13,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.primaryBlue,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: AppColors.accentBeige, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.accentBeige,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Create Order Bottom Sheet ────────────────────────────────────────────────
class CreateOrderSheet extends StatefulWidget {
  final String factoryId;
  final String productName;
  final List<FactoryProductOption> factoryProducts;

  const CreateOrderSheet({
    super.key,
    required this.factoryId,
    required this.productName,
    required this.factoryProducts,
  });

  @override
  State<CreateOrderSheet> createState() => _CreateOrderSheetState();
}

class _CreateOrderSheetState extends State<CreateOrderSheet>
    with SafeStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  List<String> materials = [];

  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _anotherPhoneController = TextEditingController();
  final _locationController = TextEditingController();
  final _cityController = TextEditingController();
  final _quantityController = TextEditingController(text: '100');
  final _packagingController = TextEditingController();
  final _specificationsController = TextEditingController();

  String? selectedProductType;
  FactoryProductOption? selectedProduct;
  String? selectedMaterial;
  String? selectedSize;
  String? selectedUrgency = 'Normal';
  DateTime? selectedDeliveryDate;
  final List<String> selectedColors = [];
  String? selectedShipping;
  List<FactoryProductOption> _factoryProducts = [];
  bool _isLoadingProducts = true;

  final List<String> urgencyLevels = ['Normal', 'Urgent', 'Very Urgent'];
  final List<String> shippingOptions = ['Standard', 'Express', 'Same Day'];

  @override
  void initState() {
    super.initState();
    _factoryProducts = List.from(widget.factoryProducts);
    _isLoadingProducts = false;
    if (_factoryProducts.isNotEmpty) {
      selectedProduct = _factoryProducts.first;
      selectedProductType = _factoryProducts.first.productName;
    }
    _quantityController.addListener(
      () => safeSetState(() {}),
    ); // ← أضيفي السطر ده
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _anotherPhoneController.dispose();
    _locationController.dispose();
    _cityController.dispose();
    _quantityController.dispose();
    _packagingController.dispose();
    _specificationsController.dispose();
    super.dispose();
  }

  double get totalPrice {
    if (selectedProduct == null) return 0;
    final priceStr = selectedProduct!.price.replaceAll(RegExp(r'[^\d.]'), '');
    final unitPrice = double.tryParse(priceStr) ?? 0;
    final qty = int.tryParse(_quantityController.text.trim()) ?? 0;
    return unitPrice * qty;
  }

  double get deposit => totalPrice * 0.3;

  String get paymentMethod => 'Bank Transfer';

  Future<void> _pickDeliveryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 14)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primaryBlue,
            onPrimary: AppColors.accentBeige,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) safeSetState(() => selectedDeliveryDate = picked);
  }

  Future<void> _submitOrder() async {
    if (!_formKey.currentState!.validate()) return;
    safeSetState(() => _isSubmitting = true);

    try {
      final token = UserProfileStore.instance.authToken ?? '';
      final body = {
        'factoryId': widget.factoryId,
        'productName': selectedProductType ?? widget.productName,
        'quantity': int.tryParse(_quantityController.text.trim()) ?? 1,
        'selectedSize': selectedSize,
        'selectedColor': selectedColors.join(', '),
        'specifications': _specificationsController.text.trim(),
        'notes': '',
        'materials': selectedMaterial ?? '',
        'manufacturingTime': selectedUrgency ?? 'Normal',
        'totalPrice': totalPrice, // ✅ اللي بيحسبه من unit price × quantity
        'deposit': deposit, // ✅ مثلاً totalPrice * 0.30
        'paymentMethod': paymentMethod,
        'currency': 'EGP', // ✅ غيري USD لـ EGP

        'deliveryDate': selectedDeliveryDate?.toIso8601String(),
        'shippingMethod': selectedShipping ?? '',
        'productData': {
          'fullName': _fullNameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'anotherPhone': _anotherPhoneController.text.trim(),
          'location': _locationController.text.trim(),
          'city': _cityController.text.trim(),
          'material': selectedMaterial,
          'size': selectedSize,
          'colors': selectedColors,
          'packaging': _packagingController.text.trim(),
          'urgency': selectedUrgency,
          'deliveryDate': selectedDeliveryDate?.toIso8601String(),
        },
      };

      final response = await http
          .post(
            apiUri('orders/create'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      if (!mounted) return;

      if (response.statusCode == 201) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order placed successfully!'),
            backgroundColor: AppColors.primaryBlue,
          ),
        );
      } else {
        final msg =
            jsonDecode(response.body)['message'] ?? 'Failed to send order';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Connection error. Check your internet.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) safeSetState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF5F0E8),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Form(
            key: _formKey,
            child: ListView(
              controller: scrollController,
              children: [
                // ── Drag Handle ──────────────────────────────────────────────
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withAlpha(80),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // ── Title ────────────────────────────────────────────────────
                const Text(
                  'Create Order',
                  style: TextStyle(
                    fontFamily: 'Lobster',
                    fontSize: 26,
                    color: AppColors.primaryBlue,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                // ── Contact Information ──────────────────────────────────────
                _buildSectionTitle('Contact Information', Icons.person_outline),
                _buildTextField(
                  controller: _fullNameController,
                  label: 'Full Name',
                  hint: 'Enter your full name',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _phoneController,
                        label: 'Phone',
                        hint: '+20 xxx xxx xxxx',
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildTextField(
                        controller: _anotherPhoneController,
                        label: 'Another Phone',
                        hint: 'Optional',
                        keyboardType: TextInputType.phone,
                        isRequired: false,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Shipping Address ─────────────────────────────────────────
                _buildSectionTitle(
                  'Shipping Address',
                  Icons.location_on_outlined,
                ),
                _buildTextField(
                  controller: _locationController,
                  label: 'Address',
                  hint: 'Enter your address',
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _cityController,
                  label: 'City',
                  hint: 'Enter city',
                ),
                const SizedBox(height: 24),

                // ── Order Details ────────────────────────────────────────────
                _buildSectionTitle('Order Details', Icons.inventory_2_outlined),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<FactoryProductOption>(
                        value: selectedProduct,
                        isExpanded: true,
                        isDense: true,
                        dropdownColor: const Color(0xFFF5F0E8),
                        decoration: InputDecoration(
                          labelText: 'Product Type',
                          filled: true,
                          fillColor: AppColors.accentBeige.withAlpha(80),
                          contentPadding: const EdgeInsets.fromLTRB(
                            12,
                            4,
                            8,
                            4,
                          ),
                          labelStyle: const TextStyle(
                            color: AppColors.primaryBlue,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: AppColors.primaryBlue,
                              width: 1.5,
                            ),
                          ),
                        ),
                        iconEnabledColor: AppColors.primaryBlue,
                        items: _factoryProducts.map((product) {
                          return DropdownMenuItem<FactoryProductOption>(
                            value: product,
                            child: SizedBox(
                              height: 44,
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: product.imageUrl.isNotEmpty
                                        ? Image.network(
                                            product.imageUrl,
                                            width: 36,
                                            height: 36,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                _productImagePlaceholder(),
                                          )
                                        : _productImagePlaceholder(),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          product.productName,
                                          style: const TextStyle(
                                            color: AppColors.navyBlue,
                                            fontFamily: 'Crimson',
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '${product.price} / ${product.unit}',
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontFamily: 'Crimson',
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                        selectedItemBuilder: (context) {
                          return _factoryProducts.map((product) {
                            return Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: product.imageUrl.isNotEmpty
                                      ? Image.network(
                                          product.imageUrl,
                                          width: 28,
                                          height: 28,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              _productImagePlaceholder(),
                                        )
                                      : _productImagePlaceholder(),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        product.productName,
                                        style: const TextStyle(
                                          color: AppColors.navyBlue,
                                          fontFamily: 'Crimson',
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList();
                        },
                        onChanged: (product) {
                          if (product == null) return;
                          safeSetState(() {
                            selectedProduct = product;
                            selectedProductType = product.productName;
                            selectedSize = null;
                            selectedColors.clear();
                          });
                        },
                        validator: (value) =>
                            value == null ? 'Product Type is required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildTextField(
                        controller: _quantityController,
                        label: 'Quantity',
                        hint: 'e.g. 100',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildDropdown(
                        value: selectedMaterial,
                        label: 'Material',
                        items: materials,
                        onChanged: (v) =>
                            safeSetState(() => selectedMaterial = v),
                        isRequired: false,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDropdown(
                        value: selectedSize,
                        label: 'Size',
                        items: selectedProduct?.availableSizes ?? [],
                        onChanged: (v) => safeSetState(() => selectedSize = v),
                        isRequired: false,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                _buildDropdown(
                  value: selectedShipping,
                  label: 'Shipping',
                  items: shippingOptions,
                  onChanged: (v) => safeSetState(() => selectedShipping = v),
                  isRequired: false,
                ),

                const SizedBox(height: 12),
                _buildDropdown(
                  value: selectedUrgency,
                  label: 'Urgency Level',
                  items: urgencyLevels,
                  onChanged: (v) => safeSetState(() => selectedUrgency = v),
                  isRequired: false,
                ),

                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _packagingController,
                        label: 'Packaging Requirements',
                        hint: 'e.g. poly bags...',
                        isRequired: false,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: _pickDeliveryDate,
                        child: AbsorbPointer(
                          child: TextFormField(
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: 'Delivery Date',
                              hintText: selectedDeliveryDate == null
                                  ? 'Pick a date'
                                  : '${selectedDeliveryDate!.day}/${selectedDeliveryDate!.month}/${selectedDeliveryDate!.year}',
                              filled: true,
                              fillColor: AppColors.accentBeige.withAlpha(80),
                              labelStyle: const TextStyle(
                                color: AppColors.primaryBlue,
                              ),
                              suffixIcon: const Icon(
                                Icons.calendar_today,
                                size: 18,
                                color: AppColors.primaryBlue,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: const BorderSide(
                                  color: AppColors.primaryBlue,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            controller: TextEditingController(
                              text: selectedDeliveryDate == null
                                  ? ''
                                  : '${selectedDeliveryDate!.day}/${selectedDeliveryDate!.month}/${selectedDeliveryDate!.year}',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Select Colors ────────────────────────────────────────────
                _buildSectionTitle('Select Colors', Icons.palette_outlined),

                if (selectedProduct == null ||
                    selectedProduct!.availableColors.isEmpty)
                  const Text(
                    'No colors added by factory for this product.',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  )
                else
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: selectedProduct!.availableColors.map((colorName) {
                      final isSelected = selectedColors.contains(colorName);
                      return GestureDetector(
                        onTap: () {
                          safeSetState(() {
                            if (isSelected) {
                              selectedColors.remove(colorName);
                            } else {
                              selectedColors.add(colorName);
                            }
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryBlue.withAlpha(30)
                                : AppColors.accentBeige.withAlpha(80),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryBlue
                                  : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                colorName,
                                style: TextStyle(
                                  fontFamily: 'Crimson',
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? AppColors.primaryBlue
                                      : Colors.black87,
                                ),
                              ),
                              if (isSelected) ...[
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.check,
                                  size: 14,
                                  color: AppColors.primaryBlue,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 24),

                // ── Order Specifications ─────────────────────────────────────
                _buildSectionTitle(
                  'Order Specifications',
                  Icons.notes_outlined,
                ),
                TextFormField(
                  controller: _specificationsController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText:
                        'Sizes breakdown, color ratios, logo placement...',
                    filled: true,
                    fillColor: AppColors.accentBeige.withAlpha(80),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(
                        color: AppColors.primaryBlue,
                        width: 1.5,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                _buildOrderSummary(),
                const SizedBox(height: 32),

                // ── Submit Button ────────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      disabledBackgroundColor: AppColors.primaryBlue.withAlpha(
                        120,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      elevation: 0,
                    ),
                    child: _isSubmitting
                        ? const CircularProgressIndicator(
                            color: AppColors.accentBeige,
                          )
                        : const Text(
                            'Submit Order',
                            style: TextStyle(
                              fontSize: 22,
                              fontFamily: 'Lobster',
                              color: AppColors.accentBeige,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    'The factory will review and confirm within 24–48 hours.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.navyBlue,
                      fontFamily: 'Crimson',
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Section Title ──────────────────────────────────────────────────────────
  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryBlue, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryBlue,
              fontFamily: 'Crimson',
            ),
          ),
        ],
      ),
    );
  }

  // ── Text Field ─────────────────────────────────────────────────────────────
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: (value) {
        if (isRequired && (value == null || value.isEmpty)) {
          return '$label is required';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: AppColors.accentBeige.withAlpha(80),
        labelStyle: const TextStyle(color: AppColors.primaryBlue),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
            width: 1.5,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // ── Dropdown ───────────────────────────────────────────────────────────────
  Widget _buildDropdown({
    required String? value,
    required String label,
    required List<String> items,
    required Function(String?) onChanged,
    bool isRequired = true,
  }) {
    final safeValue = items.contains(value) ? value : null;

    return DropdownButtonFormField<String>(
      value: safeValue,
      isExpanded: true,
      dropdownColor: const Color(0xFFF5F0E8),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.accentBeige.withAlpha(80),
        labelStyle: const TextStyle(color: AppColors.primaryBlue),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
            width: 1.5,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
      iconEnabledColor: AppColors.primaryBlue,
      items: items
          .map(
            (item) => DropdownMenuItem(
              value: item,
              child: Text(
                item,
                style: const TextStyle(color: AppColors.navyBlue),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
      validator: isRequired
          ? (value) {
              if (value == null || value.isEmpty) return '$label is required';
              return null;
            }
          : null,
    );
  }

  Widget _productImagePlaceholder() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.image_outlined,
        size: 18,
        color: AppColors.primaryBlue,
      ),
    );
  }

  Widget _buildOrderSummary() {
    if (selectedProduct == null) return const SizedBox.shrink();

    final priceStr = selectedProduct!.price.replaceAll(RegExp(r'[^\d.]'), '');
    final unitPrice = double.tryParse(priceStr) ?? 0;
    final qty = int.tryParse(_quantityController.text.trim()) ?? 0;
    final total = unitPrice * qty;
    final deposit = total * 0.3;
    final remaining = total - deposit;

    if (total == 0) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withAlpha(15),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primaryBlue.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calculate_outlined,
                color: AppColors.primaryBlue,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Text(
                'Order Summary',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: AppColors.primaryBlue,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          _summaryRow('Unit Price', '\$$unitPrice × $qty'),
          _summaryRow('Total Price', '\$${total.toStringAsFixed(2)}'),
          _summaryRow('Deposit (30%)', '\$${deposit.toStringAsFixed(2)}'),
          _summaryRow('Remaining', '\$${remaining.toStringAsFixed(2)}'),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontSize: 13,
              color: Colors.black54,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryBlue,
            ),
          ),
        ],
      ),
    );
  }
}
