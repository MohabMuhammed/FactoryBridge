import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'api/notifications_api.dart';
import 'api/factory_api.dart';
import 'profile_data_store.dart';
import 'active_requests_screen.dart';
import 'services/auto_refresh_route_aware.dart';
import 'brand_home.dart';
import 'contract.dart';
import 'chat_conversation_screen.dart';
import 'api/chat_api.dart';
import 'services/safe_state_mixin.dart';

class NotificationsScreen extends StatefulWidget {
  static const routeName = '/notifications';

  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SafeStateMixin, AutoRefreshRouteAware {
  List<NotificationModel> _notifications = [];

  bool _isLoading = true;

  String? _error;

  @override
  void initState() {
    super.initState();

    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      if (!mounted) return;

      safeSetState(() {
        _isLoading = true;

        _error = null;
      });

      final String? token = UserProfileStore.instance.authToken;

      final notifications = await NotificationsApi.fetchNotifications(token);

      if (!mounted) return;

      safeSetState(() {
        _notifications = notifications;

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      safeSetState(() {
        _error = e.toString();

        _isLoading = false;
      });
    }
  }

  Future<void> _refreshNotifications() async => _loadNotifications();

  @override
  void refreshOnResume() => _refreshNotifications();

  Future<void> _markAsRead(String notificationId) async {
    try {
      final String? token = UserProfileStore.instance.authToken;

      await NotificationsApi.markAsRead(notificationId, token);

      if (!mounted) return;

      safeSetState(() {
        final index = _notifications.indexWhere((n) => n.id == notificationId);

        if (index != -1) {
          _notifications[index] = NotificationModel(
            id: _notifications[index].id,

            title: _notifications[index].title,

            message: _notifications[index].message,

            createdAt: _notifications[index].createdAt,

            isRead: true,

            type: _notifications[index].type,

            data: _notifications[index].data,
          );
        }
      });
    } catch (_) {}
  }

  Future<void> _markAllAsRead() async {
    try {
      final String? token = UserProfileStore.instance.authToken;

      await NotificationsApi.markAllAsRead(token);

      if (!mounted) return;

      safeSetState(() {
        _notifications = _notifications
            .map(
              (n) => NotificationModel(
                id: n.id,

                title: n.title,

                message: n.message,

                createdAt: n.createdAt,

                isRead: true,

                type: n.type,

                data: n.data,
              ),
            )
            .toList();
      });
    } catch (_) {}
  }

  Future<void> _deleteNotification(String notificationId) async {
    try {
      final String? token = UserProfileStore.instance.authToken;

      await NotificationsApi.deleteNotification(notificationId, token);

      if (!mounted) return;

      safeSetState(
        () => _notifications.removeWhere((n) => n.id == notificationId),
      );
    } catch (_) {}
  }

  String _formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);

    if (diff.inDays > 0) {
      return '${diff.inDays}d ago';
    }

    if (diff.inHours > 0) {
      return '${diff.inHours}h ago';
    }

    if (diff.inMinutes > 0) {
      return '${diff.inMinutes}m ago';
    }

    return 'Just now';
  }

  void _showFactoryBottomSheet(
    BuildContext context, {

    String? factoryName,

    String? factoryLogo,

    required NotificationModel notification,
  }) {
    final factoryId = notification.data?['factoryId']?.toString();

    if (factoryId == null) {
      return;
    }

    showModalBottomSheet(
      context: context,

      backgroundColor: const Color(0xFFF9F3EC),

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),

      builder: (_) => _FactoryInfoSheet(
        factoryId: factoryId,

        factoryName: factoryName,

        factoryLogo: factoryLogo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/background1.jpeg'),

              fit: BoxFit.cover,
            ),
          ),

          child: Column(
            children: [
              _buildHeader(),

              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),

                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: _buildContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final Widget markAllReadButton =
        _notifications.isNotEmpty && _notifications.any((n) => !n.isRead)
        ? TextButton(
            onPressed: _markAllAsRead,
            child: Text(
              "Mark all read",
              style: TextStyle(
                color: AppColors.buttonBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        : const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.accentBeige,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                size: 16,
                color: AppColors.primaryBlue,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              "Notifications",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.accentBeige,
                shadows: [
                  Shadow(
                    color: Colors.black26,
                    offset: Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
          markAllReadButton,
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(Icons.error_outline, size: 48, color: AppColors.secondaryText),

            const SizedBox(height: 16),

            Text(
              'Failed to load notifications',

              style: TextStyle(color: AppColors.secondaryText),
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: _loadNotifications,

              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(
              Icons.notifications_none,
              size: 64,
              color: AppColors.borderGray,
            ),

            const SizedBox(height: 16),

            Text(
              'No notifications yet',

              style: TextStyle(color: AppColors.secondaryText, fontSize: 18),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshNotifications,

      child: ListView.builder(
        padding: const EdgeInsets.all(16),

        itemCount: _notifications.length,

        itemBuilder: (_, i) => _buildNotificationItem(_notifications[i]),
      ),
    );
  }

  Widget _buildNotificationItem(NotificationModel notification) {
    final isAccepted =
        notification.title == 'Sample Request Accepted!' ||
        notification.title == 'Order Accepted!';

    final isDeclined = notification.title == 'Order Declined';

    final isIncoming =
        notification.title == 'New Sample Request' ||
        notification.title == 'New Order Received!';

    final factoryName = notification.data?['factoryName'] as String?;

    final factoryLogo = notification.data?['factoryLogo'] as String?;

    final isOrderNotif =
        notification.data?['orderId'] != null ||
        notification.title.toLowerCase().contains('order');
    final isContractNotif = notification.type == 'contract';

    const beigeColor = Color(0xFFC8A97E);

    const beigeBg = Color(0xFFF9F3EC);

    const beigeBadgeBg = Color(0xFFF5EDE3);

    const redColor = Color(0xFFE57373);

    const redBg = Color(0xFFFFF0F0);

    return Dismissible(
      key: Key(notification.id),

      direction: DismissDirection.endToStart,

      background: Container(
        alignment: Alignment.centerRight,

        padding: const EdgeInsets.only(right: 20),

        decoration: BoxDecoration(
          color: Colors.red[400],

          borderRadius: BorderRadius.circular(12),
        ),

        child: const Icon(Icons.delete, color: Colors.white),
      ),

      onDismissed: (_) => _deleteNotification(notification.id),

      child: GestureDetector(
        onTap: () async {
          if (!notification.isRead) _markAsRead(notification.id);

          if (isIncoming) {
            await Navigator.pushNamed(
              context,

              IncomingRequestsScreen.routeName,
            );

            _loadNotifications();
          }
         if (isContractNotif) {
  final orderId = notification.data?['orderId']?.toString() ?? '';
  final contractId = notification.data?['contractId']?.toString() ?? '';
  debugPrint('orderId: $orderId, contractId: $contractId');
  if (orderId.isNotEmpty) {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ContractPage(orderId: orderId),
      ),
    );
    _loadNotifications();
  }
}
          if (notification.type == 'warning') {
            _showWarningSheet(notification);
          }
        },

        child: Container(
          margin: const EdgeInsets.only(bottom: 12),

          decoration: BoxDecoration(
            color: notification.isRead
                ? Colors.white
                : AppColors.lightBackground,

            borderRadius: BorderRadius.circular(16),

            border: Border.all(
              color: isAccepted
                  ? beigeColor.withValues(alpha: 0.6)
                  : isDeclined
                  ? redColor.withValues(alpha: 0.5)
                  : notification.isRead
                  ? Colors.grey[200]!
                  : AppColors.buttonBlue.withValues(alpha: 0.3),

              width: (isAccepted || isDeclined) ? 1.5 : 1,
            ),

            boxShadow: (isAccepted || isDeclined)
                ? [
                    BoxShadow(
                      color: (isAccepted ? beigeColor : redColor).withValues(
                        alpha: 0.15,
                      ),

                      blurRadius: 8,

                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),

          child: Column(
            children: [
              // ── Factory info bar ──
              if ((isAccepted || isDeclined) &&
                  (factoryName != null || factoryLogo != null))
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,

                    vertical: 10,
                  ),

                  decoration: BoxDecoration(
                    color: isAccepted ? beigeBg : redBg,

                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),

                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,

                        backgroundColor: (isAccepted ? beigeColor : redColor)
                            .withValues(alpha: 0.2),

                        backgroundImage:
                            factoryLogo != null && factoryLogo.isNotEmpty
                            ? NetworkImage(factoryLogo)
                            : null,

                        child: factoryLogo == null || factoryLogo.isEmpty
                            ? Icon(
                                Icons.factory,

                                size: 18,

                                color: isAccepted ? beigeColor : redColor,
                              )
                            : null,
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            GestureDetector(
                              onTap: () => _showFactoryBottomSheet(
                                context,

                                factoryName: factoryName,

                                factoryLogo: factoryLogo,

                                notification: notification,
                              ),

                              child: Text(
                                factoryName ?? 'Factory',

                                style: TextStyle(
                                  fontFamily: 'Crimson',

                                  fontWeight: FontWeight.w700,

                                  fontSize: 15,

                                  color: const Color(0xFF2D3142),

                                  decoration: TextDecoration.underline,

                                  decorationColor: beigeColor,
                                ),
                              ),
                            ),

                            Text(
                              isAccepted
                                  ? 'Responded to your ${isOrderNotif ? "order" : "request"}'
                                  : 'Declined your ${isOrderNotif ? "order" : "request"}',

                              style: TextStyle(
                                fontSize: 11,

                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,

                          vertical: 3,
                        ),

                        decoration: BoxDecoration(
                          color: isAccepted ? beigeBadgeBg : redBg,

                          borderRadius: BorderRadius.circular(20),

                          border: Border.all(
                            color: (isAccepted ? beigeColor : redColor)
                                .withValues(alpha: 0.5),
                          ),
                        ),

                        child: Row(
                          mainAxisSize: MainAxisSize.min,

                          children: [
                            Icon(
                              isAccepted ? Icons.check_circle : Icons.cancel,

                              size: 12,

                              color: isAccepted ? beigeColor : redColor,
                            ),

                            const SizedBox(width: 4),

                            Text(
                              isAccepted ? 'Accepted' : 'Declined',

                              style: TextStyle(
                                fontSize: 11,

                                color: isAccepted ? beigeColor : redColor,

                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // ── Main content ──
              Padding(
                padding: const EdgeInsets.all(16),

                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Container(
                      width: 40,

                      height: 40,

                      decoration: BoxDecoration(
                        color: isAccepted
                            ? beigeColor.withValues(alpha: 0.15)
                            : isDeclined
                            ? redColor.withValues(alpha: 0.15)
                            : AppColors.buttonBlue.withValues(alpha: 0.1),

                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: Icon(
                        isAccepted
                            ? Icons.check_circle_outline
                            : isDeclined
                            ? Icons.cancel_outlined
                            : _getNotificationIcon(notification.type),

                        color: isAccepted
                            ? beigeColor
                            : isDeclined
                            ? redColor
                            : AppColors.buttonBlue,

                        size: 20,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  notification.title,

                                  style: TextStyle(
                                    fontWeight: notification.isRead
                                        ? FontWeight.w500
                                        : FontWeight.w600,

                                    fontSize: 15,

                                    color: const Color(0xFF2D3142),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 8),

                              Text(
                                _formatTimeAgo(notification.createdAt),

                                style: TextStyle(
                                  color: Colors.grey[500],

                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 4),

                          Text(
                            notification.message,

                            style: TextStyle(
                              color: Colors.grey[600],

                              fontSize: 13,

                              height: 1.4,
                            ),
                          ),

                          // ── Action buttons ──
                          if (isAccepted)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),

                              child: SizedBox(
                                width: double.infinity,

                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,

                                      MaterialPageRoute(
                                        builder: (_) => ContractPage(
                                          orderId:
                                              notification.data?['orderId']
                                                  ?.toString() ??
                                              '',
                                        ),
                                      ),
                                    );
                                  },

                                  icon: const Icon(
                                    Icons.description_outlined,

                                    size: 16,
                                  ),

                                  label: const Text('View Contract'),

                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.buttonBlue,

                                    foregroundColor: Colors.white,

                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),

                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),

                                    textStyle: const TextStyle(
                                      fontFamily: 'Crimson',

                                      fontSize: 14,

                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                          if (isDeclined)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),

                              child: Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () {
                                        Navigator.pushReplacementNamed(
                                          context,

                                          BrandHomeScreen.routeName,
                                        );
                                      },

                                      icon: const Icon(Icons.search, size: 16),

                                      label: const Text('Find Another'),

                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red[400],

                                        foregroundColor: Colors.white,

                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),

                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),

                                        textStyle: const TextStyle(
                                          fontFamily: 'Crimson',

                                          fontSize: 13,

                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 8),

                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () async {
                                        final myId =
                                            UserProfileStore.instance.userId ??
                                            '';

                                        final factoryUserId =
                                            notification.data?['factoryUserId']
                                                ?.toString() ??
                                            '';

                                        final token =
                                            UserProfileStore.instance.authToken;

                                        // ← تأكد إن الاسم موجود

                                        final name =
                                            (factoryName != null &&
                                                factoryName.isNotEmpty)
                                            ? factoryName
                                            : (notification.data?['factoryName']
                                                      ?.toString() ??
                                                  'Factory');

                                        final logo =
                                            factoryLogo ??
                                            notification.data?['factoryLogo']
                                                ?.toString() ??
                                            '';

                                        final conversation =
                                            await ChatApi.getOrCreateConversation(
                                              myId: myId,

                                              otherId: factoryUserId,

                                              otherName:
                                                  name, // ← بيوصل صح دلوقتي

                                              otherImageUrl: logo,

                                              token: token,
                                            );

                                        if (!context.mounted) return;

                                        Navigator.pushNamed(
                                          context,

                                          ChatConversationScreen.routeName,

                                          arguments: conversation,
                                        );
                                      },

                                      icon: const Icon(
                                        Icons.chat_bubble_outline,

                                        size: 16,
                                      ),

                                      label: const Text('Contact'),

                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.buttonBlue,

                                        foregroundColor: Colors.white,

                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),

                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),

                                        textStyle: const TextStyle(
                                          fontFamily: 'Crimson',

                                          fontSize: 13,

                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),

                    if (!notification.isRead)
                      Container(
                        width: 8,

                        height: 8,

                        decoration: const BoxDecoration(
                          color: AppColors.buttonBlue,

                          shape: BoxShape.circle,
                        ),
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

  void _showWarningSheet(NotificationModel notification) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '⚠️ Official Warning',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 22,
                color: Color(0xFF2D3142),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Text(
                notification.message,
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 15,
                  color: Color(0xFF2D3142),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1C2B4A),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Understood',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Crimson',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  IconData _getNotificationIcon(String? type) {
    switch (type) {
      case 'order':
        return Icons.shopping_cart;

      case 'message':
        return Icons.message;

      case 'system':
        return Icons.info;
      case 'contract': // ✅ هنا
        return Icons.description_outlined;
      case 'warning': // ← ضيفي هنا ✅
        return Icons.warning_amber_rounded;
      default:
        return Icons.notifications;
    }
  }
}

// ── Factory Info Bottom Sheet ─────────────────────────────────────────────────

class _FactoryInfoSheet extends StatefulWidget {
  final String factoryId;

  final String? factoryName;

  final String? factoryLogo;

  const _FactoryInfoSheet({
    required this.factoryId,

    this.factoryName,

    this.factoryLogo,
  });

  @override
  State<_FactoryInfoSheet> createState() => _FactoryInfoSheetState();
}

class _FactoryInfoSheetState extends State<_FactoryInfoSheet>
    with SafeStateMixin {
  FactoryDetailModel? _details;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _loadDetails();
  }

  Future<void> _loadDetails() async {
    try {
      final token = UserProfileStore.instance.authToken;

      final details = await FactoryApi.fetchFactoryDetails(
        widget.factoryId,

        token,
      );

      if (mounted) {
        safeSetState(() {
          _details = details;

          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        safeSetState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const beigeColor = Color(0xFFC8A97E);

    const bgBeige = Color(0xFFF9F3EC);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),

      decoration: const BoxDecoration(
        color: bgBeige,

        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),

      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          Container(
            width: 40,

            height: 4,

            margin: const EdgeInsets.only(bottom: 20),

            decoration: BoxDecoration(
              color: Colors.grey[300],

              borderRadius: BorderRadius.circular(2),
            ),
          ),

          CircleAvatar(
            radius: 40,

            backgroundColor: beigeColor.withValues(alpha: 0.2),

            backgroundImage: (widget.factoryLogo?.isNotEmpty ?? false)
                ? NetworkImage(widget.factoryLogo!)
                : null,

            child: (widget.factoryLogo == null || widget.factoryLogo!.isEmpty)
                ? const Icon(Icons.factory, size: 40, color: beigeColor)
                : null,
          ),

          const SizedBox(height: 12),

          Text(
            _details?.name ?? widget.factoryName ?? 'Factory',

            style: const TextStyle(
              fontFamily: 'Crimson',

              fontWeight: FontWeight.w700,

              fontSize: 22,

              color: Color(0xFF2D3142),
            ),
          ),

          const SizedBox(height: 4),

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(24),

              child: CircularProgressIndicator(color: beigeColor),
            )
          else if (_details != null) ...[
            const SizedBox(height: 16),

            _infoRow(
              Icons.location_on_outlined,

              'Location',

              _details!.location,
            ),

            const SizedBox(height: 10),

            _infoRow(
              Icons.description_outlined,

              'About',

              _details!.description,

              maxLines: 3,
            ),

            if (_details!.certifications.isNotEmpty) ...[
              const SizedBox(height: 10),

              _infoRow(
                Icons.verified_outlined,

                'Certifications',

                _details!.certifications.join(', '),
              ),
            ],

            if (_details!.verificationStatus.isNotEmpty) ...[
              const SizedBox(height: 10),

              _infoRow(
                Icons.shield_outlined,

                'Status',

                _details!.verificationStatus,
              ),
            ],
          ],

          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _infoRow(
    IconData icon,

    String label,

    String value, {

    int maxLines = 1,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Icon(icon, size: 18, color: const Color(0xFFC8A97E)),

        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                label,

                style: const TextStyle(
                  fontFamily: 'Crimson',

                  fontSize: 12,

                  color: Colors.grey,

                  fontWeight: FontWeight.w600,
                ),
              ),

              Text(
                value,

                maxLines: maxLines,

                overflow: TextOverflow.ellipsis,

                style: const TextStyle(
                  fontFamily: 'Crimson',

                  fontSize: 14,

                  color: Color(0xFF2D3142),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
