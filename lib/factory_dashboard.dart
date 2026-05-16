import 'dart:async';
import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'factory_home.dart';
import 'active_requests_screen.dart';
import 'api/notifications_api.dart';
import 'notification_bell.dart';
import 'profile_data_store.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MODELS
// ─────────────────────────────────────────────────────────────────────────────

class RecentRequestModel {
  final String productName;
  final int units;
  final String status; // 'QUOTED' | 'In-Prod'
  final String deadline;
  const RecentRequestModel({
    required this.productName,
    required this.units,
    required this.status,
    required this.deadline,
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

class _FactoryDashboardScreenState extends State<FactoryDashboardScreen> {
  int _activeRequestsCount = 0;
  bool _isLoadingCount = true;

  // TODO: replace remaining stats with API — GET /factory/dashboard
  static const int _pendingQuotes = 2;
  static const int _activeOrders = 1;
  static const double _totalSpending = 12600;

  static const List<RecentRequestModel> _recentRequests = [
    RecentRequestModel(
      productName: 'Cotton T-shirts',
      units: 5000,
      status: 'QUOTED',
      deadline: '30/6/2026',
    ),
    RecentRequestModel(
      productName: 'Packing Boxes',
      units: 1000,
      status: 'In-Prod',
      deadline: '30/6/2026',
    ),
  ];

  Timer? _countTimer;

  @override
  void initState() {
    super.initState();
    _loadActiveRequestsCount();
    _countTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _loadActiveRequestsCount(),
    );
  }

  @override
  void dispose() {
    _countTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadActiveRequestsCount() async {
    try {
      final token = UserProfileStore.instance.authToken;
      final notifications = await NotificationsApi.fetchNotifications(
        token,
        limit: 100,
      );
      final count = notifications
          .where(
            (n) =>
                n.title == 'New Sample Request' &&
                !n.isRead &&
                n.data?['requestId'] != null,
          )
          .length;
      if (mounted) {
        setState(() {
          _activeRequestsCount = count;
          _isLoadingCount = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingCount = false);
    }
  }

  Future<void> _openActiveRequests() async {
    await Navigator.pushNamed(context, IncomingRequestsScreen.routeName);
    _loadActiveRequestsCount();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Stack(
        children: [
          Container(
            color: Colors.white,
            child: SafeArea(
              child: Column(
                children: [
                  _buildAppBar(),
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _loadActiveRequestsCount,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Dashboard',
                              style: TextStyle(
                                fontFamily: 'Crimson',
                                fontWeight: FontWeight.w700,
                                fontSize: 28,
                                color: Colors.black87,
                              ),
                            ),
                            const Text(
                              "Here's your overview",
                              style: TextStyle(
                                fontFamily: 'Crimson',
                                fontSize: 13,
                                color: Colors.black45,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _tappableStatCard(
                              title: 'Incoming requests',
                              value: _isLoadingCount
                                  ? '...'
                                  : '$_activeRequestsCount',
                              icon: Icons.receipt_long_outlined,
                              iconColor: Colors.brown,
                              onTap: _openActiveRequests,
                            ),
                            const SizedBox(height: 14),
                            _statCard(
                              title: 'Pending quotes',
                              value: '$_pendingQuotes',
                              icon: Icons.attach_money,
                              iconColor: const Color(0xFF2E7D32),
                            ),
                            const SizedBox(height: 14),
                            _statCard(
                              title: 'Active orders',
                              value: '$_activeOrders',
                              icon: Icons.inventory_2,
                              iconColor: Colors.purple,
                            ),
                            const SizedBox(height: 14),
                            _statCard(
                              title: 'Total spending',
                              value: '\$${_fmt(_totalSpending)}',
                              icon: Icons.bar_chart,
                              iconColor: const Color(0xFF2E7D32),
                              valueFontSize: 28,
                            ),
                            const SizedBox(height: 14),
                            _recentRequestsCard(),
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
            child: FactoryNavBar(selectedIndex: 1),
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
          const Icon(Icons.factory, size: 26, color: Colors.black87),
          const SizedBox(width: 6),
          Text(
            'FB',
            style: TextStyle(
              fontFamily: 'Lobster',
              fontSize: 22,
              color: AppColors.primaryBlue,
              fontWeight: FontWeight.w400,
            ),
          ),
          const Spacer(),
          const NotificationBellWidget(),
        ],
      ),
    );
  }

  // Tappable variant for Active Requests — shows chevron and navigates
  Widget _tappableStatCard({
    required String title,
    required String value,
    required IconData icon,
    Color iconColor = Colors.black87,
    double valueFontSize = 36,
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
          border: Border.all(color: const Color(0xFFEEEEEE)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                    color: Colors.black87,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: Colors.black38,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w700,
                    fontSize: valueFontSize,
                    color: Colors.black87,
                  ),
                ),
                Icon(icon, size: 42, color: iconColor),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    Color iconColor = Colors.black87,
    double valueFontSize = 36,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 17,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: valueFontSize,
                  color: Colors.black87,
                ),
              ),
              Icon(icon, size: 42, color: iconColor),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _recentRequestsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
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
              color: Colors.black87,
            ),
          ),
          const Text(
            'Your latest manufacturing inquiries',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: 12,
              color: Colors.black45,
            ),
          ),
          const SizedBox(height: 14),
          ..._recentRequests.map((req) => _requestItem(req)),
        ],
      ),
    );
  }

  static Widget _requestItem(RecentRequestModel req) {
    final isQuoted = req.status == 'QUOTED';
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
                    color: Colors.black87,
                  ),
                ),
                Text(
                  '${_fmt(req.units.toDouble())} units',
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                'View',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: Colors.black87,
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
                color: isQuoted ? Colors.black : const Color(0xFFDDDDDD),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                req.status,
                style: TextStyle(
                  color: isQuoted ? Colors.white : Colors.black87,
                  fontSize: 11,
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Deadline ${req.deadline}',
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

  static String _fmt(double v) =>
      v >= 1000 ? '${(v / 1000).toStringAsFixed(0)},000' : v.toStringAsFixed(0);
}
