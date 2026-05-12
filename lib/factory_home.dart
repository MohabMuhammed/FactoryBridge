import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'factory_dashboard.dart';
import 'settings_screen.dart';
import 'notifications_screen.dart';
import 'chat_list_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MODELS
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

// ─────────────────────────────────────────────────────────────────────────────
// FACTORY HOME SCREEN — Overview
// ─────────────────────────────────────────────────────────────────────────────

class FactoryHomeScreen extends StatefulWidget {
  static const routeName = '/factory-home';
  const FactoryHomeScreen({super.key});
  @override
  State<FactoryHomeScreen> createState() => _FactoryHomeScreenState();
}

class _FactoryHomeScreenState extends State<FactoryHomeScreen> {
  // TODO: replace all with API call — GET /factory/overview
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
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                          _buildRecentJobsCard(),
                        ],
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
            child: FactoryNavBar(selectedIndex: 0),
          ),
        ],
      ),
    );
  }

  // ── App Bar ──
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
              Navigator.pushNamed(context, NotificationsScreen.routeName);
            },
          ),
        ],
      ),
    );
  }

  // ── Revenue + Rating ──
  Widget _buildTopStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildSmallCard(
            title: 'Revenue',
            valueWidget: Text(
              '\$${_fmt(_revenue)}',
              style: const TextStyle(
                fontSize: 20,
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                color: Color(0xFF2E7D32),
              ),
            ),
            trailing: const Icon(
              Icons.monetization_on,
              size: 36,
              color: Color(0xFF2E7D32),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSmallCard(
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
            trailing: const Icon(
              Icons.star,
              size: 36,
              color: Color(0xFFFFC107),
            ),
          ),
        ),
      ],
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
            children: [valueWidget, trailing],
          ),
        ],
      ),
    );
  }

  // ── Large stat card ──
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

  // ── Capacity overview ──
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
                    '${_fmt(_totalCapacityUnits.toDouble())} Units',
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

  // ── Recent production jobs ──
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
          ..._recentJobs.map(
            (job) => Padding(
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
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.black54,
                      ),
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
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(double v) =>
      v >= 1000 ? '${(v / 1000).toStringAsFixed(0)},000' : v.toStringAsFixed(0);
}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED FACTORY NAV BAR
// Same sliding-bubble style as brand_home, 5 icons:
// Home · Dashboard · Search · Chat · Menu(Settings)
// ─────────────────────────────────────────────────────────────────────────────

class FactoryNavBar extends StatelessWidget {
  final int selectedIndex;
  const FactoryNavBar({super.key, required this.selectedIndex});

  // Matches brand_home asset names for the shared icons.
  // Dashboard uses a Material icon widget since there is no dashboard PNG asset yet.
  static const _assetIcons = [
    'assets/Home Icon.png',
    null, // dashboard — uses Material icon below
    'assets/Search Icon.png',
    'assets/Chat Icon.png',
    'assets/Menu Icon.png',
  ];

  @override
  Widget build(BuildContext context) {
    const count = 5;
    const bubbleSize = 52.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cellWidth = constraints.maxWidth / count;
          final bubbleLeft = cellWidth * (selectedIndex + 0.5) - bubbleSize / 2;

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
                // Sliding bubble indicator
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
                // Icons row
                Row(
                  children: List.generate(count, (i) {
                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _onTap(context, i),
                        child: SizedBox(
                          height: 64,
                          child: Center(child: _buildIcon(i)),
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

  Widget _buildIcon(int i) {
    final asset = _assetIcons[i];
    if (asset == null) {
      // Dashboard icon — Material icon
      return Icon(
        Icons.dashboard_outlined,
        size: 24,
        color: AppColors.iconBlue,
      );
    }
    return ColorFiltered(
      colorFilter: const ColorFilter.mode(AppColors.iconBlue, BlendMode.srcIn),
      child: Image.asset(
        asset,
        width: 24,
        height: 24,
        errorBuilder: (_, __, ___) =>
            Icon(_fallbackIcon(i), size: 24, color: AppColors.iconBlue),
      ),
    );
  }

  IconData _fallbackIcon(int i) {
    switch (i) {
      case 0:
        return Icons.home_outlined;
      case 2:
        return Icons.search;
      case 3:
        return Icons.chat_bubble_outline;
      case 4:
        return Icons.menu;
      default:
        return Icons.circle;
    }
  }

  void _onTap(BuildContext context, int i) {
    if (i == selectedIndex) return;
    switch (i) {
      case 0:
        Navigator.pushReplacementNamed(context, FactoryHomeScreen.routeName);
        break;
      case 1:
        Navigator.pushReplacementNamed(
          context,
          FactoryDashboardScreen.routeName,
        );
        break;
      case 2:
        // TODO: navigate to search screen
        break;
      case 3:
        Navigator.pushNamed(context, ChatListScreen.routeName);
        break;
      case 4:
        Navigator.pushNamed(context, SettingsScreen.routeName);
        break;
    }
  }
}
