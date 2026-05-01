import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'settings_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// DATA MODELS  (replace with real API models when backend is ready)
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

class FactoryDashboardData {
  final double revenue;
  final double rating;
  final int incomingRequests;
  final int activeProductions;
  final int currentCapacityPercent;
  final int totalCapacityUnits;
  final int availableUnits;
  final List<ProductionJobModel> recentJobs;

  const FactoryDashboardData({
    required this.revenue,
    required this.rating,
    required this.incomingRequests,
    required this.activeProductions,
    required this.currentCapacityPercent,
    required this.totalCapacityUnits,
    required this.availableUnits,
    required this.recentJobs,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// FACTORY HOME SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class FactoryHomeScreen extends StatefulWidget {
  static const routeName = '/factory-home';

  const FactoryHomeScreen({super.key});

  @override
  State<FactoryHomeScreen> createState() => _FactoryHomeScreenState();
}

class _FactoryHomeScreenState extends State<FactoryHomeScreen> {
  int _selectedNavIndex = 0;

  // ── TODO: replace with API call to fetch factory dashboard data ──
  final FactoryDashboardData _dashboardData = const FactoryDashboardData(
    revenue: 46000,
    rating: 4.3,
    incomingRequests: 5,
    activeProductions: 2,
    currentCapacityPercent: 65,
    totalCapacityUnits: 50000,
    availableUnits: 66,
    recentJobs: [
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
    ],
  );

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
            // ── App bar ──
            _buildAppBar(context),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),

            // ── Scrollable dashboard ──
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Revenue + Rating row
                    _buildTopStatsRow(),
                    const SizedBox(height: 14),

                    // Incoming requests card
                    _buildStatCard(
                      title: 'Incoming requests',
                      value: _dashboardData.incomingRequests.toString(),
                      icon: Icons.description_outlined,
                      iconColor: Colors.black87,
                    ),
                    const SizedBox(height: 14),

                    // Active production card
                    _buildStatCard(
                      title: 'Active production',
                      value: _dashboardData.activeProductions.toString(),
                      icon: Icons.inventory_2_outlined,
                      iconColor: Colors.brown,
                    ),
                    const SizedBox(height: 14),

                    // Capacity overview card
                    _buildCapacityCard(),
                    const SizedBox(height: 14),

                    // Recent production jobs card
                    _buildRecentJobsCard(),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ── Bottom Navigation Bar ──
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // WIDGETS
  // ─────────────────────────────────────────────────────────────────────────

  /// Top app bar: FB logo + settings icon
  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          // Factory logo / icon area
          Row(
            children: [
              const Icon(Icons.factory, size: 28, color: Colors.black87),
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
            ],
          ),
          const Spacer(),
          // Settings icon
          IconButton(
            icon: const Icon(Icons.settings, size: 26),
            color: Colors.black87,
            onPressed: () {
              Navigator.pushNamed(context, SettingsScreen.routeName);
            },
          ),
        ],
      ),
    );
  }

  /// Revenue card + Rating card side by side
  Widget _buildTopStatsRow() {
    return Row(
      children: [
        // Revenue
        Expanded(
          child: _buildInfoCard(
            title: 'Revenue',
            valueWidget: Text(
              '\$${_formatNumber(_dashboardData.revenue)}',
              style: const TextStyle(
                fontSize: 20,
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                color: Color(0xFF2E7D32), // green
              ),
            ),
            trailingIcon: const Icon(
              Icons.monetization_on,
              size: 38,
              color: Color(0xFF2E7D32),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Rating
        Expanded(
          child: _buildInfoCard(
            title: 'Rating',
            valueWidget: Text(
              _dashboardData.rating.toString(),
              style: const TextStyle(
                fontSize: 20,
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            trailingIcon: const Icon(
              Icons.star,
              size: 38,
              color: Color(0xFFFFC107), // amber star
            ),
          ),
        ),
      ],
    );
  }

  /// Generic small info card with title, value widget and trailing icon
  Widget _buildInfoCard({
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

  /// Generic stat card (incoming requests / active production)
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

  /// Capacity overview card with progress bar
  Widget _buildCapacityCard() {
    final capacity = _dashboardData.currentCapacityPercent / 100.0;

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
                '${_dashboardData.currentCapacityPercent}%',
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
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: capacity,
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
                    '${_formatNumber(_dashboardData.totalCapacityUnits.toDouble())} Units',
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
                    '${_dashboardData.availableUnits} Units',
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Color(0xFF2E7D32), // green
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

  /// Recent production jobs card
  Widget _buildRecentJobsCard() {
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
          // Job list
          ...(_dashboardData.recentJobs.map((job) => _buildJobItem(job))),
        ],
      ),
    );
  }

  /// Single production job row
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
              // Progress badge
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
          // Progress bar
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

  /// Bottom navigation bar
  Widget _buildBottomNavBar() {
    const navItems = [
      _NavItem(icon: Icons.home_rounded, label: 'Home'),
      _NavItem(icon: Icons.search, label: 'Search'),
      _NavItem(icon: Icons.chat_bubble_outline, label: 'Messages'),
      _NavItem(icon: Icons.person_outline, label: 'Profile'),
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
                  // TODO: navigate to corresponding screen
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
      return '${(value / 1000).toStringAsFixed(0)},000';
    }
    return value.toStringAsFixed(0);
  }
}

// Small helper class for nav items
class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
