import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'settings_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// DATA MODELS
// ─────────────────────────────────────────────────────────────────────────────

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

class RecentRequestModel {
  final String productName;
  final int units;
  final String status; // e.g. 'QUOTED', 'In-Prod'
  final String deadline;

  const RecentRequestModel({
    required this.productName,
    required this.units,
    required this.status,
    required this.deadline,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// FACTORY HOME SCREEN  (merged: overview + dashboard in one scroll)
// ─────────────────────────────────────────────────────────────────────────────

class FactoryHomeScreen extends StatefulWidget {
  static const routeName = '/factory-home';
  const FactoryHomeScreen({super.key});

  @override
  State<FactoryHomeScreen> createState() => _FactoryHomeScreenState();
}

class _FactoryHomeScreenState extends State<FactoryHomeScreen> {
  int _selectedNavIndex = 0;

  // ── TODO: replace all values below with API call GET /factory/dashboard ──

  // ── Overview section data ──
  final double _revenue = 46000;
  final double _rating = 4.3;
  final int _incomingRequests = 5;
  final int _activeProductions = 2;
  final int _capacityPercent = 65;
  final int _totalCapacityUnits = 50000;
  final int _availableUnits = 66;

  final List<ProductionJobModel> _recentJobs = const [
    ProductionJobModel(
      orderNumber: '123456',
      progressPercent: 38,
      dueDate: '10/5/2026',
    ),
    ProductionJobModel(
      orderNumber: '123457',
      progressPercent: 72,
      dueDate: '15/5/2026',
    ),
  ];

  // ── Dashboard section data ──
  final int _activeRequests = 3;
  final int _pendingQuotes = 2;
  final int _activeOrders = 1;
  final double _totalSpending = 12600;

  final List<RecentRequestModel> _recentRequests = const [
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

  // ─────────────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── OVERVIEW SECTION ──────────────────────────────────
                    _buildTopStatsRow(),
                    const SizedBox(height: 14),
                    _buildStatCard(
                      title: 'Incoming requests',
                      value: '$_incomingRequests',
                      icon: Icons.description_outlined,
                    ),
                    const SizedBox(height: 14),
                    _buildStatCard(
                      title: 'Active production',
                      value: '$_activeProductions',
                      icon: Icons.inventory_2_outlined,
                      iconColor: Colors.brown,
                    ),
                    const SizedBox(height: 14),
                    _buildCapacityCard(),
                    const SizedBox(height: 14),
                    _buildRecentProductionJobsCard(),

                    // ── DASHBOARD SECTION ─────────────────────────────────
                    const SizedBox(height: 22),
                    const Text(
                      'Dashboard',
                      style: TextStyle(
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w700,
                        fontSize: 24,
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
                    const SizedBox(height: 14),
                    _buildDashboardStatCard(
                      title: 'Active requests',
                      value: '$_activeRequests',
                      icon: Icons.receipt_long_outlined,
                      iconColor: Colors.brown,
                    ),
                    const SizedBox(height: 14),
                    _buildDashboardStatCard(
                      title: 'Pending quotes',
                      value: '$_pendingQuotes',
                      icon: Icons.attach_money,
                      iconColor: const Color(0xFF2E7D32),
                    ),
                    const SizedBox(height: 14),
                    _buildDashboardStatCard(
                      title: 'Active orders',
                      value: '$_activeOrders',
                      icon: Icons.inventory_2,
                      iconColor: Colors.purple,
                    ),
                    const SizedBox(height: 14),
                    _buildDashboardStatCard(
                      title: 'Total spending',
                      value: '\$${_formatNumber(_totalSpending)}',
                      icon: Icons.bar_chart,
                      iconColor: const Color(0xFF2E7D32),
                      valueFontSize: 28,
                    ),
                    const SizedBox(height: 14),
                    _buildRecentRequestsCard(),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // APP BAR
  // ─────────────────────────────────────────────────────────────────────────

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
          IconButton(
            icon: const Icon(
              Icons.notifications_none,
              size: 26,
              color: Colors.black87,
            ),
            onPressed: () {
              // TODO: navigate to notifications screen
            },
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // OVERVIEW WIDGETS
  // ─────────────────────────────────────────────────────────────────────────

  /// Revenue + Rating side by side
  Widget _buildTopStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildSmallInfoCard(
            title: 'Revenue',
            valueWidget: Text(
              '\$${_formatNumber(_revenue)}',
              style: const TextStyle(
                fontSize: 20,
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                color: Color(0xFF2E7D32),
              ),
            ),
            trailingIcon: const Icon(
              Icons.monetization_on,
              size: 36,
              color: Color(0xFF2E7D32),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSmallInfoCard(
            title: 'Rating',
            valueWidget: Text(
              '$_rating',
              style: const TextStyle(
                fontSize: 20,
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            trailingIcon: const Icon(
              Icons.star,
              size: 36,
              color: Color(0xFFFFC107),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSmallInfoCard({
    required String title,
    required Widget valueWidget,
    required Widget trailingIcon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(16),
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
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [valueWidget, trailingIcon],
          ),
        ],
      ),
    );
  }

  /// Large stat card — Incoming requests / Active production
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    Color iconColor = Colors.black87,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(16),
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
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 36,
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

  /// Capacity overview with progress bar
  Widget _buildCapacityCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Capacity overview',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 17,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Current capacity',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),
              Text(
                '$_capacityPercent%',
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: _capacityPercent / 100.0,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.6),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.black87),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Capacity',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                  Text(
                    '${_formatNumber(_totalCapacityUnits.toDouble())} Units',
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Available',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                  Text(
                    '$_availableUnits Units',
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Recent production jobs
  Widget _buildRecentProductionJobsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(16),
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
              color: Colors.black87,
            ),
          ),
          const Text(
            'Current manufacturing orders',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 14),
          ..._recentJobs.map((job) => _buildJobItem(job)),
        ],
      ),
    );
  }

  Widget _buildJobItem(ProductionJobModel job) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order #${job.orderNumber}',
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${job.progressPercent}% Complete',
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 11,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: job.progressPercent / 100.0,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.5),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.black54),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Due ${job.dueDate}',
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontSize: 12,
              color: Colors.black45,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // DASHBOARD WIDGETS
  // ─────────────────────────────────────────────────────────────────────────

  /// Dashboard stat card — white background to match screenshot
  Widget _buildDashboardStatCard({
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

  /// Recent production requests card
  Widget _buildRecentRequestsCard() {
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
          ..._recentRequests.map((req) => _buildRequestItem(req)),
        ],
      ),
    );
  }

  Widget _buildRequestItem(RecentRequestModel req) {
    // Determine badge color based on status
    Color badgeBg;
    Color badgeText;
    if (req.status == 'QUOTED') {
      badgeBg = Colors.black;
      badgeText = Colors.white;
    } else {
      badgeBg = const Color(0xFFDDDDDD);
      badgeText = Colors.black87;
    }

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
                  '${_formatNumber(req.units.toDouble())} units',
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: () {
                // TODO: navigate to request detail screen with req.id
              },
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
                color: badgeBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                req.status,
                style: TextStyle(
                  color: badgeText,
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

  // ─────────────────────────────────────────────────────────────────────────
  // BOTTOM NAV — 4 icons: Home, Search, Messages, Profile
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildBottomNavBar() {
    final navItems = [
      _NavItem(icon: Icons.home_rounded, label: 'Home'),
      _NavItem(icon: Icons.search, label: 'Search'),
      _NavItem(icon: Icons.chat_bubble_outline, label: 'Messages'),
      _NavItem(icon: Icons.settings_outlined, label: 'Settings'),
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
                  if (index == 3) {
                    Navigator.pushNamed(context, SettingsScreen.routeName);
                  }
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

  // ─────────────────────────────────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────────────────────────────────

  String _formatNumber(double value) {
    if (value >= 1000) {
      final thousands = (value / 1000).toStringAsFixed(0);
      return '$thousands,000';
    }
    return value.toStringAsFixed(0);
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  _NavItem({required this.icon, required this.label});
}
