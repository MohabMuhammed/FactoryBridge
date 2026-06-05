import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'api/notifications_api.dart';
import 'profile_data_store.dart';
import 'active_requests_screen.dart';
import 'brand_home.dart';

class NotificationsScreen extends StatefulWidget {
  static const routeName = '/notifications';
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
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
      setState(() { _isLoading = true; _error = null; });
      final String? token = UserProfileStore.instance.authToken;
      final notifications = await NotificationsApi.fetchNotifications(token);
      if (!mounted) return;
      setState(() { _notifications = notifications; _isLoading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  Future<void> _refreshNotifications() async => _loadNotifications();

  Future<void> _markAsRead(String notificationId) async {
    try {
      final String? token = UserProfileStore.instance.authToken;
      await NotificationsApi.markAsRead(notificationId, token);
      if (!mounted) return;
      setState(() {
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
      setState(() {
        _notifications = _notifications.map((n) => NotificationModel(
          id: n.id, title: n.title, message: n.message,
          createdAt: n.createdAt, isRead: true, type: n.type, data: n.data,
        )).toList();
      });
    } catch (_) {}
  }

  Future<void> _deleteNotification(String notificationId) async {
    try {
      final String? token = UserProfileStore.instance.authToken;
      await NotificationsApi.deleteNotification(notificationId, token);
      if (!mounted) return;
      setState(() => _notifications.removeWhere((n) => n.id == notificationId));
    } catch (_) {}
  }

  String _formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/SilksBackground.jpg'),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.iconBlue.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.white),
            ),
          ),
          const SizedBox(width: 16),
          const Text('Notifications', style: TextStyle(
            fontFamily: 'Crimson', fontSize: 28,
            fontWeight: FontWeight.bold, color: Color(0xFF2D3142),
          )),
          const Spacer(),
          if (_notifications.isNotEmpty && _notifications.any((n) => !n.isRead))
            TextButton(
              onPressed: _markAllAsRead,
              child: Text('Mark all read', style: TextStyle(
                color: AppColors.buttonBlue, fontWeight: FontWeight.w600,
              )),
            ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error_outline, size: 48, color: Colors.grey),
        const SizedBox(height: 16),
        Text('Failed to load notifications', style: TextStyle(color: Colors.grey[600])),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _loadNotifications, child: const Text('Retry')),
      ],
    ));
    if (_notifications.isEmpty) return Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.notifications_none, size: 64, color: Colors.grey[400]),
        const SizedBox(height: 16),
        Text('No notifications yet', style: TextStyle(color: Colors.grey[600], fontSize: 18)),
      ],
    ));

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
    final isAccepted = notification.title == 'Sample Request Accepted!' ||
        notification.title == 'Order Accepted!';
    final isDeclined = notification.title == 'Order Declined';
    final isIncoming = notification.title == 'New Sample Request' ||
        notification.title == 'New Order Received!';

    final factoryName = notification.data?['factoryName'] as String?;
    final factoryLogo = notification.data?['factoryLogo'] as String?;
    final isOrderNotif = notification.data?['orderId'] != null ||
        notification.title.toLowerCase().contains('order');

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
            await Navigator.pushNamed(context, IncomingRequestsScreen.routeName);
            _loadNotifications();
          }
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: notification.isRead ? Colors.white : AppColors.lightBackground,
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
            boxShadow: (isAccepted || isDeclined) ? [
              BoxShadow(
                color: (isAccepted ? beigeColor : redColor).withValues(alpha: 0.15),
                blurRadius: 8,
                offset: const Offset(0, 2),
              )
            ] : null,
          ),
          child: Column(
            children: [
              // ── Factory info bar ──
              if ((isAccepted || isDeclined) &&
                  (factoryName != null || factoryLogo != null))
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isAccepted ? beigeBg : redBg,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: (isAccepted ? beigeColor : redColor)
                            .withValues(alpha: 0.2),
                        backgroundImage: factoryLogo != null && factoryLogo.isNotEmpty
                            ? NetworkImage(factoryLogo) : null,
                        child: factoryLogo == null || factoryLogo.isEmpty
                            ? Icon(Icons.factory, size: 18,
                                color: isAccepted ? beigeColor : redColor)
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(factoryName ?? 'Factory',
                              style: const TextStyle(
                                fontFamily: 'Crimson', fontWeight: FontWeight.w700,
                                fontSize: 15, color: Color(0xFF2D3142),
                              ),
                            ),
                            Text(
                              isAccepted
                                  ? 'Responded to your ${isOrderNotif ? "order" : "request"}'
                                  : 'Declined your ${isOrderNotif ? "order" : "request"}',
                              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
                      width: 40, height: 40,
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
                                child: Text(notification.title, style: TextStyle(
                                  fontWeight: notification.isRead
                                      ? FontWeight.w500
                                      : FontWeight.w600,
                                  fontSize: 15, color: const Color(0xFF2D3142),
                                )),
                              ),
                              const SizedBox(width: 8),
                              Text(_formatTimeAgo(notification.createdAt),
                                style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(notification.message, style: TextStyle(
                            color: Colors.grey[600], fontSize: 13, height: 1.4,
                          )),

                          // ── Action buttons ──
                          if (isAccepted)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () async {
await Navigator.pushNamed(
  context,
  '/my-orders',
  arguments: {
    'factoryId': notification.data?['factoryId']?.toString() ?? '',
    'productName': notification.data?['productName'] as String? ?? '',
  },
);                                    _loadNotifications();
                                  },
                                  icon: const Icon(Icons.edit_note, size: 16),
                                  label: const Text('Go Fill Your Order Details'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.buttonBlue,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10)),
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
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.pushReplacementNamed(
                                      context, BrandHomeScreen.routeName);
                                  },
                                  icon: const Icon(Icons.search, size: 16),
                                  label: const Text('Find Another Factory'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red[400],
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10)),
                                    textStyle: const TextStyle(
                                      fontFamily: 'Crimson',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (!notification.isRead)
                      Container(
                        width: 8, height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.buttonBlue, shape: BoxShape.circle,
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

  IconData _getNotificationIcon(String? type) {
    switch (type) {
      case 'order': return Icons.shopping_cart;
      case 'message': return Icons.message;
      case 'system': return Icons.info;
      default: return Icons.notifications;
    }
  }
}