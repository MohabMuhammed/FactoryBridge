import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'constants/colors.dart';
import 'services/auto_refresh_route_aware.dart';
import 'active_requests_screen.dart';
import 'incoming_order_requests_screen.dart';
import 'factory_product_setup.dart';
import 'notification_bell.dart';
import 'widgets/role_aware_nav_bar.dart';
import 'widgets/ai_assistant_bubble.dart';
import 'api/factory_api.dart';
import 'reviews_details_screen.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api/api_config.dart';
import 'api/notifications_api.dart';
import 'models/review_model.dart';
import 'profile_data_store.dart';
import 'services/safe_state_mixin.dart';

class ProductionJobModel {
  final String orderNumber;
  final int progressPercent;
  final String dueDate;
  const ProductionJobModel({
    required this.orderNumber,
    required this.progressPercent,
    required this.dueDate,
  });
}

class FactoryRequestItem {
  final String id;
  final String productName;
  final int units;
  final String requestType;
  final bool isOrder;
  final DateTime createdAt;

  const FactoryRequestItem({
    required this.id,
    required this.productName,
    required this.units,
    required this.requestType,
    required this.isOrder,
    required this.createdAt,
  });
}

class FactoryHomeScreen extends StatefulWidget {
  static const routeName = '/factory-home';
  const FactoryHomeScreen({super.key});
  @override
  State<FactoryHomeScreen> createState() => _FactoryHomeScreenState();
}

class _FactoryHomeScreenState extends State<FactoryHomeScreen>
    with AutoRefreshRouteAware, SafeStateMixin {
  static const Duration _minLoadDuration = Duration(milliseconds: 800);

  double _rating = 0;
  int _newReviewsCount = 0;
  int _incomingSampleRequestsCount = 0;
  int _incomingOrderRequestsCount = 0;
  bool _isLoadingIncomingRequests = true;
  bool _ratingLoading = true;
  bool _incomingHasLoaded = false;
  bool _ratingHasLoaded = false;
  Timer? _incomingCountTimer;

  List<FactoryProductOption> _factoryProducts = [];
  List<FactoryRequestItem> _recentRequests = [];

  @override
  void initState() {
    super.initState();
    try {
      _refreshProductOptions();
      _loadFactoryRating(showShimmer: true).catchError((e) {
        print('Error loading factory rating: $e');
      });
      _loadIncomingRequestsCount(showShimmer: true).catchError((e) {
        print('Error loading incoming requests: $e');
      });
    } catch (e) {
      print('Error in FactoryHomeScreen initState: $e');
    }

    _incomingCountTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _loadIncomingRequestsCount().catchError((e) {
        print('Error in periodic requests load: $e');
      }),
    );
  }

  @override
  void dispose() {
    _incomingCountTimer?.cancel();
    super.dispose();
  }

  Future<void> _refreshProductOptions() async {
    _factoryProducts = UserProfileStore.instance.current?.factoryProducts ?? [];
    await _loadFactoryRating(showShimmer: true);
    safeSetState(() {});
  }

  Future<void> _loadIncomingRequestsCount({bool showShimmer = false}) async {
    final startTime = DateTime.now();
    if (showShimmer) safeSetState(() => _isLoadingIncomingRequests = true);
    try {
      final token = UserProfileStore.instance.authToken;
      if (token == null || token.isEmpty) {
        if (mounted) {
          final elapsed = DateTime.now().difference(startTime);
          if (elapsed < _minLoadDuration) {
            await Future.delayed(_minLoadDuration - elapsed);
          }
          safeSetState(() => _isLoadingIncomingRequests = false);
        }
        return;
      }

      final notifications = await NotificationsApi.fetchNotifications(
        token,
        limit: 100,
      );
      final notificationsFiltered = notifications
          .where(
            (n) =>
                ((n.title == 'New Sample Request' &&
                    n.data?['requestId'] != null) ||
                (n.title == 'New Order Received!' &&
                    n.data?['orderId'] != null)),
          )
          .toList();
      notificationsFiltered.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      // Fetch factory sample requests from backend for more accurate data
      List<Map<String, dynamic>> sampleRequests = [];
      try {
        final url = apiUri('sample-requests/factory');
        final res = await http.get(
          url,
          headers: {'Authorization': 'Bearer $token'},
        );
        if (res.statusCode == 200) {
          final body = jsonDecode(res.body) as Map<String, dynamic>;
          sampleRequests = List<Map<String, dynamic>>.from(body['data'] ?? []);
        }
      } catch (e) {
        debugPrint('Failed to load sample requests from backend: $e');
      }

      // Merge notifications and backend sample requests, dedupe by id
      final Map<String, FactoryRequestItem> byId = {};
      for (final n in notificationsFiltered) {
        final item = _toFactoryRequestItem(n);
        if (item != null) byId[item.id] = item;
      }
      for (final s in sampleRequests) {
        try {
          final id = (s['_id'] ?? s['id'])?.toString();
          if (id == null) continue;
          if (byId.containsKey(id)) continue;
          final productName = s['productName']?.toString() ?? '';
          final qty = (s['quantity'] as num?)?.toInt() ?? 0;
          final createdAt = s['createdAt'] != null
              ? DateTime.parse(s['createdAt'] as String)
              : DateTime.now();
          byId[id] = FactoryRequestItem(
            id: id,
            productName: productName,
            units: qty,
            requestType: 'Sample',
            isOrder: false,
            createdAt: createdAt,
          );
        } catch (_) {}
      }

      final merged = byId.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final recent = merged.take(3).toList();

      final sampleCount = notificationsFiltered
          .where(
            (n) =>
                !n.isRead &&
                n.title == 'New Sample Request' &&
                n.data?['requestId'] != null,
          )
          .length;
      final orderCount = notificationsFiltered
          .where(
            (n) =>
                !n.isRead &&
                n.title == 'New Order Received!' &&
                n.data?['orderId'] != null,
          )
          .length;

      if (mounted) {
        final elapsed = DateTime.now().difference(startTime);
        if (elapsed < _minLoadDuration) {
          await Future.delayed(_minLoadDuration - elapsed);
        }
        safeSetState(() {
          _incomingSampleRequestsCount = sampleCount;
          _incomingOrderRequestsCount = orderCount;
          _recentRequests = recent;
          _isLoadingIncomingRequests = false;
        });
        _incomingHasLoaded = true;
      }
    } catch (e) {
      print('Error loading incoming requests: $e');
      if (mounted) {
        final elapsed = DateTime.now().difference(startTime);
        if (elapsed < _minLoadDuration) {
          await Future.delayed(_minLoadDuration - elapsed);
        }
        safeSetState(() => _isLoadingIncomingRequests = false);
      }
    }
  }

  FactoryRequestItem? _toFactoryRequestItem(NotificationModel n) {
    final productName = n.data?['productName']?.toString();
    if (productName == null) return null;
    final quantity = int.tryParse(n.data?['quantity']?.toString() ?? '') ?? 0;
    final isOrder = n.title == 'New Order Received!';
    final orderId = n.data?['orderId']?.toString();
    final sampleRequestId = n.data?['requestId']?.toString();
    final requestId = isOrder ? orderId : sampleRequestId;
    if (requestId == null) return null;

    return FactoryRequestItem(
      id: requestId,
      productName: productName,
      units: quantity,
      requestType: isOrder ? 'Order' : 'Sample',
      isOrder: isOrder,
      createdAt: n.createdAt,
    );
  }

  Future<void> _openActiveRequests() async {
    await Navigator.pushNamed(context, IncomingRequestsScreen.routeName);
    _loadIncomingRequestsCount();
  }

  Future<void> _openRequest(FactoryRequestItem request) async {
    if (request.isOrder) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              IncomingOrderRequestsScreen(highlightOrderId: request.id),
        ),
      );
    } else {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              IncomingRequestsScreen(highlightRequestId: request.id),
        ),
      );
    }
    _loadIncomingRequestsCount();
  }

  Future<void> _openOrderRequests() async {
    await Navigator.pushNamed(context, IncomingOrderRequestsScreen.routeName);
    _loadIncomingRequestsCount();
  }

  Future<void> _loadFactoryRating({bool showShimmer = false}) async {
    final startTime = DateTime.now();
    if (showShimmer) safeSetState(() => _ratingLoading = true);
    final token = UserProfileStore.instance.authToken;
    if (token == null || token.isEmpty) {
      debugPrint('Warning: No token available for loading factory rating');
      final elapsed = DateTime.now().difference(startTime);
      if (elapsed < _minLoadDuration) {
        await Future.delayed(_minLoadDuration - elapsed);
      }
      safeSetState(() => _ratingLoading = false);
      return;
    }

    try {
      final profile = UserProfileStore.instance.current;
      if (profile == null) {
        safeSetState(() => _ratingLoading = false);
        return;
      }

      final currentFactoryProfile = await FactoryApi.fetchCurrentFactoryProfile(
        token,
      );
      final factoryProfileId = currentFactoryProfile?.id;
      if (currentFactoryProfile != null && currentFactoryProfile.rating > 0) {
        profile.rating = currentFactoryProfile.rating;
      }

      final List<ReviewModel> reviews =
          (factoryProfileId != null && factoryProfileId.isNotEmpty)
          ? await FactoryApi.fetchFactoryReviews(factoryProfileId, token)
          : <ReviewModel>[];
      debugPrint('Reviews: ${reviews.length}');

      final average = reviews.isNotEmpty
          ? reviews.fold<double>(0.0, (sum, review) => sum + review.rating) /
                reviews.length
          : (currentFactoryProfile?.rating ?? profile.rating);

      final notifications = await NotificationsApi.fetchNotifications(
        token,
        limit: 100,
      );
      debugPrint('Notifications: ${notifications.length}');

      final newReviews = notifications
          .where((n) => n.type == 'review' && !n.isRead)
          .length;
      debugPrint('Review notifs: $newReviews');

      if (mounted) {
        final elapsed = DateTime.now().difference(startTime);
        if (elapsed < _minLoadDuration) {
          await Future.delayed(_minLoadDuration - elapsed);
        }
        safeSetState(() {
          _rating = average;
          _newReviewsCount = newReviews;
          _ratingLoading = false;
        });
        _ratingHasLoaded = true;
      }

      if (UserProfileStore.instance.current != null) {
        UserProfileStore.instance.current!.rating = average;
        await UserProfileStore.instance.saveSession();
      }
    } catch (error) {
      debugPrint('Error loading factory rating: $error');
      if (mounted) {
        final elapsed = DateTime.now().difference(startTime);
        if (elapsed < _minLoadDuration) {
          await Future.delayed(_minLoadDuration - elapsed);
        }
        safeSetState(() => _ratingLoading = false);
      }
    }
  }

  Future<void> _refreshFactoryHomeData() async {
    await Future.wait([
      _refreshProductOptions(),
      _loadIncomingRequestsCount(showShimmer: true),
    ]);
  }

  Future<void> _navigateToProductSetup() async {
    await Navigator.pushNamed(context, FactoryProductSetupScreen.routeName);
    _refreshFactoryHomeData();
  }

  @override
  void refreshOnResume() => _refreshFactoryHomeData();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Stack(
        children: [
          Container(
            color: AppColors.lightBackground,
            child: SafeArea(
              child: Column(
                children: [
                  _buildAppBar(),
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        await Future.wait([
                          _refreshProductOptions(),
                          _loadIncomingRequestsCount(showShimmer: true),
                        ]);
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildProductSetupBanner(),
                            _buildRatingCard(),
                            const SizedBox(height: 14),
                            _buildIncomingSampleRequestsCard(),
                            const SizedBox(height: 14),
                            _buildIncomingOrderRequestsCard(),
                            const SizedBox(height: 14),
                            _buildRecentRequestsCard(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(bottom: 97, right: 27, child: const AiAssistantBubble()),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: const RoleAwareNavBar(selectedIndex: 0),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
                  color: AppColors.navyBlue,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                'Bridging Factories to brands',
                style: TextStyle(
                  fontFamily: 'Lobster',
                  fontSize: 12,
                  color: AppColors.navyBlue.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
          const Spacer(),
          const NotificationBellWidget(color: AppColors.navyBlue, size: 25),
        ],
      ),
    );
  }

  bool get _hasProductOptions =>
      _factoryProducts.any((product) => product.isValid);

  Widget _buildProductSetupBanner() {
    final isComplete = _hasProductOptions;
    return GestureDetector(
      onTap: _navigateToProductSetup,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.navyBlue,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isComplete
                ? Colors.transparent
                : AppColors.accentBeige.withValues(alpha: 0.3),
            width: 1.6,
          ),
          boxShadow: [
            const BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.06),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
            if (!isComplete)
              BoxShadow(
                color: AppColors.accentBeige.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isComplete
                        ? 'Your production options are ready'
                        : 'Complete your products and materials',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentBeige,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isComplete
                        ? '${_factoryProducts.length} saved item${_factoryProducts.length == 1 ? '' : 's'} • Tap to edit or add more.'
                        : 'Add products, pricing and minimum order details so buyers can find you faster.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.accentBeige.withValues(alpha: 0.9),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              isComplete ? Icons.edit : Icons.add_circle_outline,
              size: 28,
              color: AppColors.accentBeige,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomingRequestCountCard({
    required String title,
    required int count,
    required bool isLoading,
    required Color iconColor,
    required IconData iconData,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primaryBlue.withValues(alpha: 0.12),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.06),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                      color: AppColors.navyBlue,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: AppColors.accentBeige,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                isLoading
                    ? _buildLoadingValuePlaceholder(width: 110, height: 28)
                    : Text(
                        '$count requests',
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 24,
                          color: AppColors.navyBlue,
                        ),
                      ),
                Icon(iconData, size: 42, color: iconColor),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomingSampleRequestsCard() {
    return _buildIncomingRequestCountCard(
      title: 'Incoming sample requests',
      count: _incomingSampleRequestsCount,
      isLoading: _isLoadingIncomingRequests,
      iconColor: AppColors.primaryBlue,
      iconData: Icons.science_outlined,
      onTap: _openActiveRequests,
    );
  }

  Widget _buildLoadingValuePlaceholder({
    double width = 90,
    double height = 26,
  }) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE8E8E8),
      highlightColor: const Color(0xFFF5F5F5),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFFE8E8E8),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _buildIncomingOrderRequestsCard() {
    return _buildIncomingRequestCountCard(
      title: 'Incoming order requests',
      count: _incomingOrderRequestsCount,
      isLoading: _isLoadingIncomingRequests,
      iconColor: AppColors.navyBlue,
      iconData: Icons.receipt_long_outlined,
      onTap: _openOrderRequests,
    );
  }

  void _openRatingDetails() {
    Navigator.pushNamed(context, ReviewsDetailsScreen.routeName);
  }

  Widget _buildRatingCard() {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _openRatingDetails,
      child: _buildSmallCard(
        title: 'Rating',
        valueWidget: _ratingLoading
            ? _buildLoadingValuePlaceholder(width: 110, height: 30)
            : Text(
                _rating > 0 ? _rating.toStringAsFixed(1) : 'No rating yet',
                style: const TextStyle(
                  fontSize: 23,
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyBlue,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
        trailing: SizedBox(
          width: 48,
          height: 48,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.star, size: 36, color: Color(0xFFFFC107)),
              if (_newReviewsCount > 0)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      '$_newReviewsCount',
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
    );
  }

  Widget _buildSmallCard({
    required String title,
    required Widget valueWidget,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.12),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.06),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: AppColors.navyBlue,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: valueWidget,
                ),
              ),
              const SizedBox(width: 8),
              trailing,
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentRequestsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.12),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.06),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent production requests',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 17,
              color: AppColors.navyBlue,
            ),
          ),
          Text(
            'Your latest manufacturing inquiries',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: 12,
              color: AppColors.navyBlue.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 14),
          if (_isLoadingIncomingRequests)
            ...List.generate(3, (_) => _buildRecentRequestLoadingPlaceholder())
          else if (_recentRequests.isEmpty)
            const Text(
              'No recent requests yet.',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontSize: 13,
                color: Colors.black54,
              ),
            )
          else
            ..._recentRequests.map((req) => _requestItem(req)),
        ],
      ),
    );
  }

  Widget _buildRecentRequestLoadingPlaceholder() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Shimmer.fromColors(
        baseColor: const Color(0xFFE8E8E8),
        highlightColor: const Color(0xFFF5F5F5),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFE8E8E8),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(height: 16, width: 150, color: const Color(0xFFE8E8E8)),
              const SizedBox(height: 7),
              Container(height: 12, width: 100, color: const Color(0xFFE8E8E8)),
              const SizedBox(height: 10),
              Container(height: 20, width: 56, color: const Color(0xFFE8E8E8)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _requestItem(FactoryRequestItem req) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  req.productName,
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.navyBlue,
                  ),
                ),
                Text(
                  '${_fmt(req.units.toDouble())} units',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 12,
                    color: AppColors.navyBlue.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
            OutlinedButton(
              onPressed: () => _openRequest(req),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                foregroundColor: AppColors.navyBlue,
                side: BorderSide(
                  color: AppColors.navyBlue.withValues(alpha: 0.12),
                  width: 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'View',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                req.requestType,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _formatTimeAgo(req.createdAt),
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontSize: 12,
                color: Colors.black45,
              ),
            ),
          ],
        ),
        const Divider(height: 24, color: Color(0xFFEEEEEE)),
      ],
    );
  }

  String _formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  String _fmt(double v) =>
      v >= 1000 ? '${(v / 1000).toStringAsFixed(0)},000' : v.toStringAsFixed(0);
}

// Legacy FactoryNavBar removed — using RoleAwareNavBar widget instead.
