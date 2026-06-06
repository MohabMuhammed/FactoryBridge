import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'factory_dashboard.dart';
import 'settings_screen.dart';
import 'chat_list_screen.dart';
import 'factory_product_setup.dart';
import 'notification_bell.dart';
import 'api/factory_api.dart';
import 'api/notifications_api.dart';
import 'profile_data_store.dart';
import 'services/chat_unread_notifier.dart';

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

class FactoryHomeScreen extends StatefulWidget {
  static const routeName = '/factory-home';
  const FactoryHomeScreen({super.key});
  @override
  State<FactoryHomeScreen> createState() => _FactoryHomeScreenState();
}

class _FactoryHomeScreenState extends State<FactoryHomeScreen> {
  double _revenue = 0;
  double _rating = 0;
  int _newReviewsCount = 0;
  int _activeProductions = 0;
  int _capacityPercent = 0;
  int _totalCapacityUnits = 0;
  int _availableUnits = 0;

  List<FactoryProductOption> _factoryProducts = [];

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
  void initState() {
    super.initState();
    _refreshProductOptions();
    _loadFactoryRating();
  }

  void _refreshProductOptions() {
    _factoryProducts = UserProfileStore.instance.current?.factoryProducts ?? [];
    _loadFactoryRating();
    if (mounted) setState(() {});
  }

  Future<void> _loadFactoryRating() async {
    final token = UserProfileStore.instance.authToken;
    if (token == null || token.isEmpty) return;

    try {
      final profile = await FactoryApi.fetchCurrentFactoryProfile(token);
      if (profile == null) return;

      final reviews = await FactoryApi.fetchFactoryReviews(profile.id, token);
      debugPrint('Reviews: ${reviews.length}');

      final average = reviews.isNotEmpty
          ? reviews.fold<double>(0.0, (sum, review) => sum + review.rating) /
                reviews.length
          : profile.rating;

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
        setState(() {
          _rating = average;
          _newReviewsCount = newReviews;
        });
      }

      if (UserProfileStore.instance.current != null) {
        UserProfileStore.instance.current!.rating = average;
        await UserProfileStore.instance.saveSession();
      }
    } catch (error) {
      debugPrint('Error loading factory rating: $error');
    }
  }

  Future<void> _navigateToProductSetup() async {
    await Navigator.pushNamed(context, FactoryProductSetupScreen.routeName);
    _refreshProductOptions();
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
                      onRefresh: () async => _refreshProductOptions(),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildProductSetupBanner(),
                            _buildTopStatsRow(),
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
          color: isComplete
              ? AppColors.lightBackground
              : const Color(0xFFEEF5FF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isComplete ? Colors.transparent : AppColors.primaryBlue,
            width: 1.6,
          ),
          boxShadow: isComplete
              ? []
              : [
                  BoxShadow(
                    color: AppColors.primaryBlue.withOpacity(0.14),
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
                      color: isComplete
                          ? Colors.black87
                          : AppColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isComplete
                        ? '${_factoryProducts.length} saved item${_factoryProducts.length == 1 ? '' : 's'} • Tap to edit or add more.'
                        : 'Add products, pricing and minimum order details so buyers can find you faster.',
                    style: TextStyle(
                      fontSize: 13,
                      color: isComplete
                          ? Colors.black54
                          : AppColors.primaryBlue.withOpacity(0.9),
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
              color: AppColors.primaryBlue,
            ),
          ],
        ),
      ),
    );
  }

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
              _rating > 0 ? _rating.toStringAsFixed(1) : 'No rating yet',
              style: const TextStyle(
                fontSize: 20,
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                color: Colors.black87,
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
        color: AppColors.lightBackground,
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
            children: [
              Expanded(child: valueWidget),
              const SizedBox(width: 8),
              trailing,
            ],
          ),
        ],
      ),
    );
  }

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
        color: AppColors.lightBackground,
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

  Widget _buildCapacityCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lightBackground,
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

  Widget _buildRecentJobsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lightBackground,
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

// ── FactoryNavBar ──
class FactoryNavBar extends StatefulWidget {
  final int selectedIndex;
  const FactoryNavBar({super.key, required this.selectedIndex});

  @override
  State<FactoryNavBar> createState() => _FactoryNavBarState();
}

class _FactoryNavBarState extends State<FactoryNavBar> {
  static const _assetIcons = [
    'assets/Home Icon.png',
    null,
    'assets/Chat Icon.png',
    'assets/Menu Icon.png',
  ];

  int _chatUnreadCount = 0;
  VoidCallback? _chatListener;
  Timer? _chatTimer;

  @override
  void initState() {
    super.initState();
    _refreshChatCount();
    // listen to shared notifier for immediate updates when available
    _chatListener = () {
      if (!mounted) return;
      setState(
        () => _chatUnreadCount = ChatUnreadNotifier.instance.count.value,
      );
    };
    ChatUnreadNotifier.instance.count.addListener(_chatListener!);
    ChatUnreadNotifier.instance.refresh();
    _chatTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _refreshChatCount(),
    );
  }

  @override
  void dispose() {
    _chatTimer?.cancel();
    if (_chatListener != null) {
      ChatUnreadNotifier.instance.count.removeListener(_chatListener!);
    }
    super.dispose();
  }

  Future<void> _refreshChatCount() async {
    try {
      await ChatUnreadNotifier.instance.refresh();
      if (!mounted) return;
      setState(
        () => _chatUnreadCount = ChatUnreadNotifier.instance.count.value,
      );
    } catch (_) {
      // keep current value on error
    }
  }

  @override
  Widget build(BuildContext context) {
    const count = 4;
    const bubbleSize = 48.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cellWidth = constraints.maxWidth / count;
          final bubbleLeft =
              cellWidth * (widget.selectedIndex + 0.5) - bubbleSize / 2;

          return Container(
            height: 70,
            decoration: BoxDecoration(
              color: AppColors.navyBlue,
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 270),
                  curve: Curves.easeOutQuad,
                  left: bubbleLeft,
                  top: (70 - bubbleSize) / 2,
                  width: bubbleSize,
                  height: bubbleSize,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.accentBeige,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Row(
                  children: List.generate(count, (i) {
                    final isSelected = widget.selectedIndex == i;
                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _onTap(context, i),
                        child: SizedBox(
                          height: 70,
                          child: Center(
                            child: _buildIconWithBadge(i, isSelected),
                          ),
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

  Widget _buildIconWithBadge(int i, bool isSelected) {
    final icon = _buildIcon(i, isSelected);
    if (i != 2 || _chatUnreadCount == 0) return icon;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(
          right: -8,
          top: -8,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            child: Text(
              '$_chatUnreadCount',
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
    );
  }

  Widget _buildIcon(int i, bool isSelected) {
    final asset = _assetIcons[i];
    final iconColor = isSelected
        ? AppColors.navyBlue
        : Colors.white.withValues(alpha: 0.65);
    if (asset == null) {
      return Icon(Icons.dashboard_outlined, size: 24, color: iconColor);
    }
    return ColorFiltered(
      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
      child: Image.asset(
        asset,
        width: 24,
        height: 24,
        errorBuilder: (context, error, stack) =>
            Icon(_fallbackIcon(i), size: 24, color: iconColor),
      ),
    );
  }

  IconData _fallbackIcon(int i) {
    switch (i) {
      case 0:
        return Icons.home_outlined;
      case 2:
        return Icons.chat_bubble_outline;
      case 3:
        return Icons.menu;
      default:
        return Icons.circle;
    }
  }

  void _onTap(BuildContext context, int i) {
    if (i == widget.selectedIndex) return;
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
        Navigator.pushNamed(
          context,
          ChatListScreen.routeName,
        ).then((_) => _refreshChatCount());
        break;
      case 3:
        Navigator.pushNamed(context, SettingsScreen.routeName);
        break;
    }
  }
}
