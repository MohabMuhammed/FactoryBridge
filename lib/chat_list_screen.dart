import 'package:flutter/material.dart';
import 'api/chat_api.dart';
import 'models/chat_models.dart';
import 'services/auto_refresh_route_aware.dart';
import 'profile_data_store.dart';
import 'widgets/role_aware_nav_bar.dart';
import 'chat_conversation_screen.dart';
import 'services/chat_unread_notifier.dart';
import 'services/safe_state_mixin.dart';

class ChatListScreen extends StatefulWidget {
  static const routeName = '/chat-list';

  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen>
    with SafeStateMixin, AutoRefreshRouteAware {
  bool _isLoading = true;
  String _error = '';
  List<ChatConversationModel> _conversations = [];

  static const Color _navy = Color(0xFF081B36);
  static const Color _beige = Color(0xFFF5EDE3);
  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    safeSetState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final token = UserProfileStore.instance.authToken;
      final data = await ChatApi.fetchConversations(token);
      await ChatUnreadNotifier.instance.ensureInitialized();
      if (!mounted) return;
      safeSetState(() {
        _conversations = data
            .where((c) => c.participantName != 'FactoryBridge Support')
            .map(ChatUnreadNotifier.instance.applyLocalReadOverrides)
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      safeSetState(() {
        _error = 'Unable to load chats. Please try again.';
        _isLoading = false;
      });
    }
  }

  @override
  void refreshOnResume() => _loadConversations();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _beige,
      extendBody: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: _navy,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Messages',
          style: TextStyle(
            fontFamily: 'Crimson',
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
      ),
      body: _buildBody(),
      bottomNavigationBar: const RoleAwareNavBar(selectedIndex: 2),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: _navy));
    }

    if (_error.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _navy,
                  foregroundColor: Colors.white,
                ),
                onPressed: _loadConversations,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_conversations.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64, color: _navy),
            SizedBox(height: 16),
            Text(
              'No conversations yet.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Crimson',
                color: Colors.black54,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: _navy,
      onRefresh: _loadConversations,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemCount: _conversations.length,
        separatorBuilder: (_, i) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final conversation = _conversations[index];
          return _buildConversationRow(conversation);
        },
      ),
    );
  }

  Widget _buildConversationRow(ChatConversationModel conversation) {
    final formattedTime = _formatTime(conversation.lastUpdated);
    return Dismissible(
      key: ValueKey(conversation.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Delete conversation'),
                content: const Text(
                  'Are you sure you want to delete this conversation? This cannot be undone.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: const Text(
                      'Delete',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ) ??
            false;
      },
      onDismissed: (direction) async {
        await _deleteConversation(conversation);
      },
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: GestureDetector(
        onTap: () async {
          safeSetState(() {
            final idx = _conversations.indexOf(conversation);
            if (idx != -1) {
              _conversations[idx] = ChatConversationModel(
                id: conversation.id,
                title: conversation.title,
                lastMessage: conversation.lastMessage,
                lastUpdated: conversation.lastUpdated,
                unreadCount: 0,
                participantName: conversation.participantName,
                participantImageUrl: conversation.participantImageUrl,
              );
            }
          });

          await Navigator.pushNamed(
            context,
            ChatConversationScreen.routeName,
            arguments: conversation,
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFE8D8C4),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: _navy.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: _beige,
                backgroundImage: conversation.participantImageUrl.isNotEmpty
                    ? NetworkImage(conversation.participantImageUrl)
                    : null,
                child: conversation.participantImageUrl.isEmpty
                    ? Text(
                        conversation.participantName.isNotEmpty
                            ? conversation.participantName[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          color: _navy,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conversation.participantName,
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                        color: _navy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      conversation.lastMessage,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formattedTime,
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 12,
                      color: Colors.black45,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (conversation.unreadCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _navy,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        conversation.unreadCount.toString(),
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteConversation(ChatConversationModel conversation) async {
    final token = UserProfileStore.instance.authToken;
    final removedIndex = _conversations.indexOf(conversation);

    if (removedIndex != -1) {
      safeSetState(() => _conversations.removeAt(removedIndex));
    }

    final success = await ChatApi.deleteConversation(conversation.id, token);
    if (!success) {
      if (mounted) {
        safeSetState(() {
          _conversations.insert(
            removedIndex.clamp(0, _conversations.length),
            conversation,
          );
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete conversation')),
        );
      }
      return;
    }

    final currentCount = ChatUnreadNotifier.instance.count.value;
    ChatUnreadNotifier.instance.count.value =
        (currentCount - conversation.unreadCount).clamp(0, currentCount);
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    if (now.difference(time).inDays == 0) {
      return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
    }
    return "${time.month}/${time.day}";
  }
}