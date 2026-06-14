import 'dart:async';
import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'api/factory_api.dart';
import 'models/review_model.dart';
import 'profile_data_store.dart';

class ReviewsDetailsScreen extends StatefulWidget {
  static const routeName = '/reviews-details';

  const ReviewsDetailsScreen({super.key});

  @override
  State<ReviewsDetailsScreen> createState() => _ReviewsDetailsScreenState();
}

class _ReviewsDetailsScreenState extends State<ReviewsDetailsScreen> {
  bool _isLoading = true;
  String? _error;
  List<ReviewModel> _reviews = [];

  static const _navy = Color(0xFF1C2B4A);
  static const _gold = Color(0xFFC8A97E);
  static const _border = Color(0xFFE8E2DA);
  static const _textPrimary = Color(0xFF1C2B4A);
  static const _textSecondary = Color(0xFF7A7A8A);
  static const Duration _minLoadDuration = Duration(milliseconds: 800);

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    final startTime = DateTime.now();
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final token = UserProfileStore.instance.authToken;
    if (token == null || token.isEmpty) {
      final elapsed = DateTime.now().difference(startTime);
      if (elapsed < _minLoadDuration) {
        await Future.delayed(_minLoadDuration - elapsed);
      }
      setState(() {
        _isLoading = false;
        _error = 'Unable to load reviews: missing authentication token.';
      });
      return;
    }

    try {
      final currentFactoryProfile = await FactoryApi.fetchCurrentFactoryProfile(
        token,
      );
      final factoryId = currentFactoryProfile?.id;

      if (factoryId == null || factoryId.isEmpty) {
        final elapsed = DateTime.now().difference(startTime);
        if (elapsed < _minLoadDuration) {
          await Future.delayed(_minLoadDuration - elapsed);
        }
        setState(() {
          _isLoading = false;
          _error = 'Unable to load reviews: factory profile not found.';
        });
        return;
      }

      final reviews = await FactoryApi.fetchFactoryReviews(factoryId, token);
      if (mounted) {
        final elapsed = DateTime.now().difference(startTime);
        if (elapsed < _minLoadDuration) {
          await Future.delayed(_minLoadDuration - elapsed);
        }
        setState(() {
          _reviews = reviews;
          _isLoading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        final elapsed = DateTime.now().difference(startTime);
        if (elapsed < _minLoadDuration) {
          await Future.delayed(_minLoadDuration - elapsed);
        }
        setState(() {
          _isLoading = false;
          _error = 'Unable to load reviews. Please try again.';
        });
      }
    }
  }

  Widget _buildReviewItem(ReviewModel review) {
    final comment = review.comment.trim();
    final hasComment = comment.isNotEmpty;
    final userImageUrl = review.userImageUrl?.trim();
    final hasBrandImage =
        userImageUrl != null &&
        userImageUrl.isNotEmpty &&
        (userImageUrl.startsWith('http://') ||
            userImageUrl.startsWith('https://'));
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: _navy,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _gold.withValues(alpha: 0.25),
                      width: 2,
                    ),
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: hasBrandImage
                      ? Image.network(
                          userImageUrl!,
                          fit: BoxFit.cover,
                          width: 50,
                          height: 50,
                          errorBuilder: (_, __, ___) => Container(
                            color: _gold.withValues(alpha: 0.14),
                            alignment: Alignment.center,
                            child: Text(
                              review.userName.isNotEmpty
                                  ? review.userName[0].toUpperCase()
                                  : 'B',
                              style: const TextStyle(
                                color: _gold,
                                fontWeight: FontWeight.w800,
                                fontSize: 20,
                                fontFamily: 'Crimson',
                              ),
                            ),
                          ),
                        )
                      : Container(
                          color: _gold.withValues(alpha: 0.14),
                          alignment: Alignment.center,
                          child: Text(
                            review.userName.isNotEmpty
                                ? review.userName[0].toUpperCase()
                                : 'B',
                            style: const TextStyle(
                              color: _gold,
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                              fontFamily: 'Crimson',
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.userName.isNotEmpty
                            ? review.userName
                            : 'Brand review',
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Rated this factory',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Color(0xFFFFC107),
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        review.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Review comment',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  hasComment
                      ? comment
                      : 'This review did not include a comment.',
                  style: TextStyle(
                    fontSize: 15,
                    color: hasComment ? _textPrimary : _textSecondary,
                  ),
                  textAlign: TextAlign.left,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadReviews,
                color: _gold,
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: _border),
                            ),
                            child: Text(
                              _error!,
                              style: const TextStyle(
                                fontSize: 16,
                                color: _textPrimary,
                              ),
                            ),
                          ),
                        ],
                      )
                    : _reviews.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 16),
                          Center(
                            child: Text(
                              'No reviews yet.',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF7A7A8A),
                              ),
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _reviews.length,
                        itemBuilder: (context, index) {
                          return _buildReviewItem(_reviews[index]);
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: AppColors.navyBlue,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Reviews',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.navyBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
