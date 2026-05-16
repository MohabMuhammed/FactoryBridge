import 'package:flutter/foundation.dart';
import '../api/chat_api.dart';
import '../profile_data_store.dart';

class ChatUnreadNotifier {
  ChatUnreadNotifier._();
  static final ChatUnreadNotifier instance = ChatUnreadNotifier._();

  final ValueNotifier<int> count = ValueNotifier<int>(0);

  Future<void> refresh() async {
    try {
      final token = UserProfileStore.instance.authToken;
      final c = await ChatApi.getTotalUnreadCount(token);
      count.value = c;
    } catch (_) {
      // keep current value on error
    }
  }

  void dispose() {
    count.dispose();
  }
}
