import 'dart:async';
import 'package:flutter/foundation.dart';
import '../api/notifications_api.dart';
import '../profile_data_store.dart';

class NotificationService {
  NotificationService._internal();
  static final NotificationService instance = NotificationService._internal();

  final ValueNotifier<int> unreadCount = ValueNotifier<int>(0);
  Timer? _pollTimer;
  bool _started = false;

  void _ensureStarted() {
    if (_started) return;
    _started = true;
    // initial load
    refresh();
    _pollTimer = Timer.periodic(const Duration(seconds: 30), (_) => refresh());
  }

  Future<void> refresh() async {
    try {
      final token = UserProfileStore.instance.authToken;
      final count = await NotificationsApi.getUnreadCount(token);
      unreadCount.value = count;
    } catch (_) {
      // ignore errors and keep previous value
    }
  }

  void start() => _ensureStarted();

  void dispose() {
    _pollTimer?.cancel();
    unreadCount.dispose();
  }
}
