import 'package:flutter/material.dart';
import 'notifications_screen.dart';
import 'constants/colors.dart';
import 'services/notification_service.dart';

/// Drop-in bell icon for any app bar.
/// Uses a shared `NotificationService` so all instances show the same unread count.
class NotificationBellWidget extends StatelessWidget {
  final Color? color;
  final double? size;

  const NotificationBellWidget({super.key, this.color, this.size});

  @override
  Widget build(BuildContext context) {
    // ensure background polling has started
    NotificationService.instance.start();

    return ValueListenableBuilder<int>(
      valueListenable: NotificationService.instance.unreadCount,
      builder: (context, unread, _) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () async {
            await Navigator.pushNamed(context, NotificationsScreen.routeName);
            await NotificationService.instance.refresh();
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.notifications_none,
                size: size ?? 28,
                color: color ?? AppColors.accentBeige,
              ),
              if (unread > 0)
                Positioned(
                  left: -1,
                  bottom: -5,
                  child: IgnorePointer(
                    ignoring: true,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 15,
                        minHeight: 15,
                      ),
                      child: Text(
                        '$unread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
