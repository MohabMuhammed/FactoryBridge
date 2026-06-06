import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'factory_home.dart';
import 'notification_bell.dart';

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

class _FactoryDashboardScreenState extends State<FactoryDashboardScreen> {
  // TODO: replace remaining stats with API — GET /factory/dashboard
  static const int _pendingQuotes = 2;
  static const int _activeOrders = 1;

  static const List<DashboardJobModel> _recentJobs = [
    DashboardJobModel(
      orderNumber: '123456',
      progressPercent: 38,
      dueDate: '10/5/2026',
    ),
    DashboardJobModel(
      orderNumber: '123457',
      progressPercent: 72,
      dueDate: '15/5/2026',
    ),
  ];

  @override
  void initState() {
    super.initState();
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
                      onRefresh: () async {},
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
                                color: AppColors.navyBlue,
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
                            _recentJobsCard(),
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
                'Bridging Factories to Fashion',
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

  static Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    Color iconColor = AppColors.accentBeige,
    double valueFontSize = 36,
  }) {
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
          Text(
            title,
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
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: valueFontSize,
                  color: AppColors.navyBlue,
                ),
              ),
              Icon(icon, size: 42, color: iconColor),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _recentJobsCard() {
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
            'Current manufacturing orders',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: 12,
              color: AppColors.navyBlue.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 14),
          ..._recentJobs.map((job) => _jobItem(job)),
        ],
      ),
    );
  }

  static Widget _jobItem(DashboardJobModel job) {
    return Column(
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
                color: AppColors.navyBlue,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${job.progressPercent}% Complete',
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 11,
                  color: Colors.white,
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
            backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.15),
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.primaryBlue,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Due ${job.dueDate}',
          style: TextStyle(
            fontFamily: 'Crimson',
            fontSize: 12,
            color: AppColors.navyBlue.withValues(alpha: 0.75),
          ),
        ),
        const Divider(height: 24, color: Color(0xFFEEEEEE)),
      ],
    );
  }
}
