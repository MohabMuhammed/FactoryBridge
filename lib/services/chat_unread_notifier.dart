import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/chat_api.dart';
import '../models/chat_models.dart';
import '../profile_data_store.dart';

class ChatUnreadNotifier {
  ChatUnreadNotifier._();
  static final ChatUnreadNotifier instance = ChatUnreadNotifier._();

  static const _storageKey = 'chat_read_baselines';

  final ValueNotifier<int> count = ValueNotifier<int>(0);
  final Map<String, int> _readBaselines = {};
  bool _initialized = false;
  Timer? _refreshTimer;
  bool _refreshInProgress = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        _readBaselines.clear();
        data.forEach((key, value) {
          _readBaselines[key] = value is int
              ? value
              : int.tryParse(value.toString()) ?? 0;
        });
      }
    } catch (_) {
      // ignore storage errors
    }
    _initialized = true;
  }

  Future<void> _saveBaselines() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(_readBaselines));
    } catch (_) {
      // ignore storage errors
    }
  }

  void _startPeriodicRefresh() {
    if (_refreshTimer != null) return;
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => refresh(),
    );
  }

  Future<void> ensureInitialized() async {
    await _ensureInitialized();
  }

  int _adjustedUnread(String chatId, int serverUnread) {
    if (serverUnread <= 0) return 0;
    final baseline = _readBaselines[chatId] ?? 0;
    if (serverUnread > baseline) return serverUnread - baseline;
    return serverUnread == baseline ? 0 : serverUnread;
  }

  bool _reconcileBaseline(String chatId, int serverUnread) {
    final baseline = _readBaselines[chatId] ?? 0;
    if (baseline > serverUnread) {
      _readBaselines[chatId] = serverUnread;
      return true;
    }
    return false;
  }

  ChatConversationModel applyLocalReadOverrides(
    ChatConversationModel conversation,
  ) {
    _reconcileBaseline(conversation.id, conversation.unreadCount);
    final adjusted = _adjustedUnread(conversation.id, conversation.unreadCount);
    return ChatConversationModel(
      id: conversation.id,
      title: conversation.title,
      lastMessage: conversation.lastMessage,
      lastUpdated: conversation.lastUpdated,
      unreadCount: adjusted,
      participantName: conversation.participantName,
      participantImageUrl: conversation.participantImageUrl,
    );
  }

  int adjustedTotalCount(List<ChatConversationModel> conversations) {
    return conversations
        .where((c) => c.participantName != 'FactoryBridge Support')
        .map((c) => _adjustedUnread(c.id, c.unreadCount))
        .fold<int>(0, (sum, value) => sum + value);
  }

  Future<void> markConversationRead(String chatId, int readCount) async {
    await _ensureInitialized();
    if (readCount <= 0) return;

    final currentBaseline = _readBaselines[chatId] ?? 0;
    _readBaselines[chatId] = currentBaseline + readCount;
    await _saveBaselines();

    final currentCount = count.value;
    count.value = (currentCount - readCount).clamp(0, currentCount);
  }

  Future<void> _syncBaselinesWithServer(
    List<ChatConversationModel> conversations,
  ) async {
    var dirty = false;
    for (final conversation in conversations) {
      if (_reconcileBaseline(conversation.id, conversation.unreadCount)) {
        dirty = true;
      }
    }
    if (dirty) {
      await _saveBaselines();
    }
  }

  Future<void> refresh() async {
    await _ensureInitialized();
    if (_refreshInProgress) return;
    _refreshInProgress = true;
    try {
      final token = UserProfileStore.instance.authToken;
      final conversations = await ChatApi.fetchConversations(token);
      await _syncBaselinesWithServer(conversations);
      count.value = adjustedTotalCount(conversations);
      _startPeriodicRefresh();
    } catch (_) {
      // keep current value on error
    } finally {
      _refreshInProgress = false;
    }
  }

  void dispose() {
    _refreshTimer?.cancel();
    count.dispose();
  }
}
