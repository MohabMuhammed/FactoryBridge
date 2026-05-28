import 'dart:async';
import 'package:flutter/material.dart';
import 'api/notifications_api.dart';
import 'notifications_screen.dart';
import 'profile_data_store.dart';
import 'constants/colors.dart';

/// Drop-in bell icon for any app bar.
/// Self-contained: manages its own unread badge, polls every 30 s,
/// and refreshes after returning from NotificationsScreen.
class NotificationBellWidget extends StatefulWidget {
  final Color? color;
  final double? size;

  const NotificationBellWidget({
    super.key,
    this.color,
    this.size,
  });

  @override
  State<NotificationBellWidget> createState() => _NotificationBellWidgetState();
}

class _NotificationBellWidgetState extends State<NotificationBellWidget> {
  int _unreadCount = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final token = UserProfileStore.instance.authToken;
      final count = await NotificationsApi.getUnreadCount(token);
      if (mounted) setState(() => _unreadCount = count);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onTap: () async {
            await Navigator.pushNamed(context, NotificationsScreen.routeName);
            _refresh();
          },
          child: Icon(
            Icons.notifications_none,
            size: widget.size ?? 22,
            color: widget.color ?? AppColors.accentBeige,
          ),
        ),
        if (_unreadCount > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                '$_unreadCount',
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
}
