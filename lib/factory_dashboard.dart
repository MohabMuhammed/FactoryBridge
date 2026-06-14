import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'constants/colors.dart';
import 'notification_bell.dart';
import 'widgets/role_aware_nav_bar.dart';
import 'widgets/ai_assistant_bubble.dart';
import 'factory_active_orders_screen.dart';
import 'done_orders.dart';
import 'active_requests_screen.dart';
import 'services/auto_refresh_route_aware.dart';
import 'services/safe_state_mixin.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api/api_config.dart';
import 'api/notifications_api.dart';
import 'api/production_order_api.dart';
import 'profile_data_store.dart';

// ignore_for_file: use_build_context_synchronously

// ─────────────────────────────────────────────────────────────────────────────
// MODELS
// ─────────────────────────────────────────────────────────────────────────────

class RecentRequestModel {
  final String id;
  final String productName;
  final int units;
  final String status;
  final String? statusCode;
  final bool isSample;
  final DateTime createdAt;
  final String dateLabel;

  const RecentRequestModel({
    required this.id,
    required this.productName,
    required this.units,
    required this.status,
    required this.statusCode,
    this.isSample = false,
    required this.createdAt,
    required this.dateLabel,
  });
}

class DashboardJobModel {
  final String orderNumber;
  final int progressPercent;
  final String dueDate;
  const DashboardJobModel({
    required this.orderNumber,
    required this.progressPercent,
    required this.dueDate,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// FACTORY DASHBOARD SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class FactoryDashboardScreen extends StatefulWidget {
  static const routeName = '/factory-dashboard';
  const FactoryDashboardScreen({super.key});

  @override
  State<FactoryDashboardScreen> createState() => _FactoryDashboardScreenState();
}

class _FactoryDashboardScreenState extends State<FactoryDashboardScreen>
    with AutoRefreshRouteAware, SafeStateMixin {
  static const Duration _minLoadDuration = Duration(milliseconds: 800);

  int _activeOrders = 0;
  int _completedOrders = 0;
  List<RecentRequestModel> _recentJobs = [];
  List<Map<String, dynamic>> _offers = [];
  bool _offersLoading = false;
  bool _ordersLoading = false;

  @override
  void initState() {
    super.initState();
    _loadOffers();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    safeSetState(() => _ordersLoading = true);
    try {
      final token = UserProfileStore.instance.authToken ?? '';
      final accepted = await ProductionOrderApi.getAcceptedOrders(token);
      final completed = await ProductionOrderApi.getCompletedOrders(token);
      final delivering = await ProductionOrderApi.getDeliveringOrders(token);
      final recent = await _fetchRecentRequests(token);
      final filteredAccepted = accepted
          .where(
            (o) =>
                o.status != 'out_for_delivery' &&
                o.status != 'order_at_your_location',
          )
          .toList();
      safeSetState(() {
        _activeOrders = filteredAccepted.length;
        _completedOrders = completed.length + delivering.length;
        _recentJobs = recent;
      });
    } catch (e) {
      debugPrint('Failed to load active orders data: $e');
    }
    await Future.delayed(_minLoadDuration);
    safeSetState(() => _ordersLoading = false);
  }

  Future<void> _loadOffers() async {
    safeSetState(() => _offersLoading = true);
    try {
      final token = UserProfileStore.instance.authToken;
      final url = apiUri('factory/offers');
      final res = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final offers = List<Map<String, dynamic>>.from(body['data'] ?? []);
        safeSetState(() {
          _offers = offers;
        });
      }
    } catch (_) {}
    await Future.delayed(_minLoadDuration);
    safeSetState(() => _offersLoading = false);
  }

  bool _isOfferExpired(Map<String, dynamic> offer) {
    final expiry = offer['expiryDate'] != null
        ? DateTime.tryParse(offer['expiryDate'].toString())
        : null;
    return expiry != null && expiry.isBefore(DateTime.now());
  }

  Future<List<RecentRequestModel>> _fetchRecentRequests(String? token) async {
    // Prefer backend recent production jobs endpoint for accurate data
    try {
      final jobs = await ProductionOrderApi.getRecentProductionJobs(
        token ?? '',
      );
      final mapped = jobs.map((j) {
        return RecentRequestModel(
          id: j.id,
          productName: j.productName,
          units: j.quantity,
          status: j.getStatusDisplay(),
          statusCode: j.status,
          isSample: (j.type?.toLowerCase() == 'sample'),
          createdAt: j.createdAt,
          dateLabel:
              '${j.createdAt.day}/${j.createdAt.month}/${j.createdAt.year}',
        );
      }).toList();
      return mapped.take(3).toList();
    } catch (e) {
      debugPrint(
        'Failed to fetch recent jobs from backend, falling back to notifications: $e',
      );
      final notifications = await NotificationsApi.fetchNotifications(
        token,
        limit: 200,
      );

      // Keep any notification that references a request or order id so history remains
      final referenced = notifications
          .where(
            (n) => n.data?['requestId'] != null || n.data?['orderId'] != null,
          )
          .toList();

      // Group by the request/order id and pick the latest notification per id
      final Map<String, NotificationModel> latestById = {};
      for (final n in referenced) {
        final String? id =
            n.data?['requestId']?.toString() ?? n.data?['orderId']?.toString();
        if (id == null) continue;
        final existing = latestById[id];
        if (existing == null || n.createdAt.isAfter(existing.createdAt)) {
          latestById[id] = n;
        }
      }

      final recentRequests = latestById.values.map((n) {
        final quantityValue = n.data?['quantity'];
        final product = n.data?['productName'] as String? ?? n.message;
        final statusFromData = n.data?['status'] as String?;
        final statusLabel = statusFromData ?? n.title;
        final isSample =
            n.title.toLowerCase().contains('sample') ||
            (n.data?['requestId'] != null && (n.data?['orderId'] == null));
        return RecentRequestModel(
          id:
              n.data?['orderId']?.toString() ??
              n.data?['requestId']?.toString() ??
              n.id,
          productName: product,
          units: quantityValue is int
              ? quantityValue
              : int.tryParse(quantityValue?.toString() ?? '') ?? 0,
          status: statusLabel,
          statusCode: statusFromData,
          isSample: isSample,
          createdAt: n.createdAt,
          dateLabel:
              '${n.createdAt.day}/${n.createdAt.month}/${n.createdAt.year}',
        );
      }).toList();

      recentRequests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return recentRequests.take(3).toList();
    }
  }

  Future<void> _deleteOffer(String offerId) async {
    try {
      final token = UserProfileStore.instance.authToken;
      final url = apiUri('factory/offers/$offerId');
      await http.delete(url, headers: {'Authorization': 'Bearer $token'});
      _loadOffers();
    } catch (_) {}
  }

  @override
  void refreshOnResume() async {
    await _loadOrders();
    await _loadOffers();
  }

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
                  const Divider(height: 1, color: AppColors.borderGray),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        await Future.wait([_loadOrders(), _loadOffers()]);
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // My Offers Card
                            _myOffersCard(),
                            const SizedBox(height: 14),
                            // Active Orders Card
                            _buildActiveOrdersCard(),
                            const SizedBox(height: 14),
                            // Done Orders Card
                            _buildDoneOrdersCard(),
                            const SizedBox(height: 14),
                            // Recent Production Jobs Card
                            _buildRecentJobsCard(),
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
            child: const RoleAwareNavBar(selectedIndex: 1),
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

  // Build Active Orders Card
  Widget _buildActiveOrdersCard() {
    return GestureDetector(
      onTap: () =>
          Navigator.pushNamed(context, FactoryActiveOrdersScreen.routeName),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primaryBlue.withValues(alpha: 0.12),
            width: 2,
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
              'Active Orders',
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: AppColors.navyBlue,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ordersLoading
                    ? _buildLoadingValuePlaceholder()
                    : Text(
                        '$_activeOrders',
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 36,
                          color: AppColors.navyBlue,
                        ),
                      ),
                const Icon(
                  Icons.inventory_2,
                  size: 42,
                  color: AppColors.primaryBlue,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Tap to manage',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 11,
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build Recent Production Jobs Card with actual data
  Widget _buildLoadingValuePlaceholder({
    double width = 110,
    double height = 28,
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

  Widget _buildRecentJobLoadingPlaceholder() {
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

  Widget _buildOfferLoadingPlaceholder() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Shimmer.fromColors(
        baseColor: AppColors.accentBeige.withValues(alpha: 0.15),
        highlightColor: AppColors.accentBeige.withValues(alpha: 0.3),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.accentBeige.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.accentBeige.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14,
                      width: 120,
                      color: AppColors.accentBeige.withValues(alpha: 0.15),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 12,
                      width: 90,
                      color: AppColors.accentBeige.withValues(alpha: 0.15),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentJobsCard() {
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
            'Recent production jobs',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 17,
              color: AppColors.navyBlue,
            ),
          ),
          Text(
            'Last 3 production requests',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: 12,
              color: AppColors.navyBlue.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 14),
          if (_ordersLoading)
            ...List.generate(3, (_) => _buildRecentJobLoadingPlaceholder())
          else if (_recentJobs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No recent production requests yet',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 14,
                    color: Colors.black45,
                  ),
                ),
              ),
            )
          else
            ..._recentJobs.map((job) => _buildJobItem(job)),
        ],
      ),
    );
  }

  // Build individual job item (compact layout)
  Widget _buildJobItem(RecentRequestModel job) {
    final statusColor = job.status == 'Sample request'
        ? AppColors.primaryBlue
        : AppColors.navyBlue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.productName,
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppColors.navyBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${job.units} units',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 12,
                      color: AppColors.navyBlue.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Text(
                      job.status,
                      style: TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Compact View button aligned to the top
            OutlinedButton(
              onPressed: () => _viewRecentJob(job),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                foregroundColor: AppColors.primaryBlue,
                side: BorderSide(
                  color: AppColors.primaryBlue.withValues(alpha: 0.18),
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

        const SizedBox(height: 8),

        // Date row (status is already above on the left)
        if (job.dateLabel.isNotEmpty)
          Text(
            'Received ${job.dateLabel}',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: 11,
              color: AppColors.navyBlue.withValues(alpha: 0.6),
            ),
          ),

        const SizedBox(height: 10),
        const Divider(height: 1, color: Color(0xFFEEEEEE)),
      ],
    );
  }

  Future<void> _viewRecentJob(RecentRequestModel job) async {
    final token = UserProfileStore.instance.authToken ?? '';
    // First try: fetch order details directly using the id referenced in the
    // notification. If that works, route based on the order status.
    try {
      final details = await ProductionOrderApi.getOrderDetails(job.id, token);
      if (!mounted) return;
      final ctx = context;
      final status = details.status.toLowerCase();
      if (status == 'done' || status == 'delivered') {
        Navigator.push(
          ctx,
          MaterialPageRoute(
            builder: (_) =>
                DoneOrdersScreen(initialTabIndex: 1, highlightOrderId: job.id),
          ),
        );
      } else {
        Navigator.pushNamed(ctx, FactoryActiveOrdersScreen.routeName);
      }
      return;
    } catch (_) {
      // If direct fetch fails (the id might be a request id or different id),
      // search the cached lists from the backend to locate the job.
      try {
        final completed = await ProductionOrderApi.getCompletedOrders(token);
        final accepted = await ProductionOrderApi.getAcceptedOrders(token);
        final delivering = await ProductionOrderApi.getDeliveringOrders(token);
        if (!mounted) return;
        final ctx = context;

        bool foundInCompleted = completed.any(
          (o) =>
              o.id == job.id ||
              o.orderId == job.id ||
              (o.productName == job.productName && o.quantity == job.units),
        );

        if (foundInCompleted) {
          Navigator.push(
            ctx,
            MaterialPageRoute(
              builder: (_) => DoneOrdersScreen(
                initialTabIndex: 1,
                highlightOrderId: job.id,
              ),
            ),
          );
          return;
        }

        bool foundInActive =
            accepted.any(
              (o) =>
                  o.id == job.id ||
                  o.orderId == job.id ||
                  (o.productName == job.productName && o.quantity == job.units),
            ) ||
            delivering.any(
              (o) =>
                  o.id == job.id ||
                  o.orderId == job.id ||
                  (o.productName == job.productName && o.quantity == job.units),
            );

        if (foundInActive) {
          Navigator.pushNamed(ctx, FactoryActiveOrdersScreen.routeName);
          return;
        }
      } catch (_) {
        // ignore and fall back to status code
      }
      if (!mounted) return;
      final ctx = context;

      // If this looks like a sample request, open the incoming requests
      // screen and highlight the specific request.
      if (job.isSample) {
        Navigator.push(
          ctx,
          MaterialPageRoute(
            builder: (_) => IncomingRequestsScreen(highlightRequestId: job.id),
          ),
        );
        return;
      }

      // Fallback: use the notification status code if available, otherwise
      // default to the active orders screen.
      final status = job.statusCode?.toLowerCase();
      if (status == 'done' || status == 'delivered') {
        Navigator.push(
          ctx,
          MaterialPageRoute(
            builder: (_) =>
                DoneOrdersScreen(initialTabIndex: 1, highlightOrderId: job.id),
          ),
        );
      } else {
        Navigator.pushNamed(ctx, FactoryActiveOrdersScreen.routeName);
      }
    }
  }

  // Build Done Orders Card
  Widget _buildDoneOrdersCard() {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, DoneOrdersScreen.routeName),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.navyBlue.withValues(alpha: 0.12),
            width: 2,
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
              'Done Orders',
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: AppColors.navyBlue,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ordersLoading
                    ? _buildLoadingValuePlaceholder()
                    : Text(
                        '$_completedOrders',
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 36,
                          color: AppColors.navyBlue,
                        ),
                      ),
                const Icon(
                  Icons.check_circle,
                  size: 42,
                  color: AppColors.navyBlue,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.navyBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Tap to view',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 11,
                  color: AppColors.navyBlue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _myOffersCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.navyBlue,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.accentBeige.withValues(alpha: 0.3),
          width: 1.4,
        ),
        boxShadow: [
          const BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.08),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
          BoxShadow(
            color: AppColors.accentBeige.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'My Offers',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: AppColors.accentBeige,
                ),
              ),
              TextButton.icon(
                onPressed: _showAddOfferDialog,
                icon: const Icon(
                  Icons.add,
                  size: 18,
                  color: AppColors.accentBeige,
                ),
                label: const Text(
                  'Add Offer',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    color: AppColors.accentBeige,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_offersLoading)
            _buildOfferLoadingPlaceholder()
          else if (_offers.isEmpty)
            const Text(
              'No offers yet. Add your first offer!',
              style: TextStyle(
                fontFamily: 'Crimson',
                color: AppColors.accentBeige,
                fontSize: 14,
              ),
            )
          else
            ..._offers.map((offer) => _offerItem(offer)),
        ],
      ),
    );
  }

  Widget _offerItem(Map<String, dynamic> offer) {
    final isExpired = _isOfferExpired(offer);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accentBeige,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${offer['discountPercent']}%',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: AppColors.navyBlue,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer['title'] ?? '',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: isExpired
                        ? Colors.grey.shade600
                        : AppColors.accentBeige,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Min. order: ${offer['minimumOrder'] ?? ''}',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 13,
                    color: isExpired
                        ? Colors.grey.shade600
                        : AppColors.accentBeige.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 4),
                const SizedBox(height: 4),

                if ((offer['promoCode'] ?? '').toString().isNotEmpty)
                  Text(
                    'Code: ${offer['promoCode']}',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 13,
                      color: AppColors.accentBeige,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                if (offer['expiryDate'] != null)
                  Text(
                    'Expiry: ${DateTime.tryParse(offer['expiryDate'].toString()) != null ? _formatDate(DateTime.parse(offer['expiryDate'].toString())) : offer['expiryDate']}',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 12,
                      color: isExpired
                          ? Colors.grey.shade600
                          : AppColors.accentBeige.withValues(alpha: 0.8),
                    ),
                  ),
                if (isExpired) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Expired',
                      style: TextStyle(
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!isExpired)
            IconButton(
              icon: const Icon(
                Icons.edit,
                color: AppColors.accentBeige,
                size: 20,
              ),
              onPressed: () => _showOfferDialog(offer: offer),
            ),
          IconButton(
            icon: Icon(
              Icons.delete_outline,
              color: isExpired ? Colors.grey : Colors.redAccent,
              size: 20,
            ),
            onPressed: isExpired ? null : () => _deleteOffer(offer['_id']),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _updateOfferExpiry(String offerId, DateTime? expiryDate) async {
    try {
      final token = UserProfileStore.instance.authToken;
      final url = apiUri('factory/offers/$offerId');
      await http.patch(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'expiryDate': expiryDate?.toIso8601String()}),
      );
      await _loadOffers();
    } catch (_) {}
  }

  void _showOfferDialog({Map<String, dynamic>? offer}) {
    final isEdit = offer != null;
    final titleCtrl = TextEditingController(text: offer?['title'] ?? '');
    final discountCtrl = TextEditingController(
      text: offer?['discountPercent']?.toString() ?? '',
    );
    final minOrderCtrl = TextEditingController(
      text: offer?['minimumOrder'] ?? '',
    );
    final descCtrl = TextEditingController(text: offer?['description'] ?? '');
    final promoCtrl = TextEditingController(text: offer?['promoCode'] ?? '');
    DateTime? selectedDate = offer?['expiryDate'] != null
        ? DateTime.tryParse(offer!['expiryDate'].toString())
        : null;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setDialogState) => AlertDialog(
          title: Text(
            isEdit ? 'Edit Offer' : 'Add Offer',
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  enabled: !isEdit,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g. Bulk Order Discount',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: discountCtrl,
                  enabled: !isEdit,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Discount %',
                    hintText: 'e.g. 50',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: minOrderCtrl,
                  enabled: !isEdit,
                  decoration: const InputDecoration(
                    labelText: 'Minimum Order',
                    hintText: 'e.g. 200 units',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtrl,
                  enabled: !isEdit,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: promoCtrl,
                  enabled: !isEdit,
                  decoration: const InputDecoration(
                    labelText: 'Promo Code',
                    hintText: 'e.g. SUMMER20',
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx2,
                      initialDate:
                          selectedDate ??
                          DateTime.now().add(const Duration(days: 30)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey.shade400),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          selectedDate == null
                              ? 'Expiry Date (optional)'
                              : 'Expires: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                          style: TextStyle(
                            fontFamily: 'Crimson',
                            fontSize: 16,
                            color: selectedDate == null
                                ? Colors.grey
                                : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (selectedDate != null)
                  TextButton(
                    onPressed: () {
                      setDialogState(() => selectedDate = null);
                    },
                    child: const Text('Clear expiry date'),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                if (isEdit) {
                  await _updateOfferExpiry(
                    offer['_id'].toString(),
                    selectedDate,
                  );
                } else {
                  try {
                    final token = UserProfileStore.instance.authToken;
                    final url = apiUri('factory/offers');
                    await http.post(
                      url,
                      headers: {
                        'Authorization': 'Bearer $token',
                        'Content-Type': 'application/json',
                      },
                      body: jsonEncode({
                        'title': titleCtrl.text,
                        'discountPercent':
                            int.tryParse(discountCtrl.text.trim()) ?? 0,
                        'promoCode': promoCtrl.text.trim(),
                        'minimumOrder': minOrderCtrl.text,
                        'description': descCtrl.text,
                        'expiryDate': selectedDate?.toIso8601String(),
                      }),
                    );
                    _loadOffers();
                  } catch (_) {}
                }
              },
              child: Text(
                isEdit ? 'Save' : 'Add',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddOfferDialog() {
    _showOfferDialog();
  }
}
