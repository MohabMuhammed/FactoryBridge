import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'api/chat_api.dart';
import 'models/chat_models.dart';
import 'profile_data_store.dart';
import 'chat_conversation_screen.dart';
import 'services/chat_unread_notifier.dart';

class ChatListScreen extends StatefulWidget {
  static const routeName = '/chat-list';

  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  bool _isLoading = true;
  String _error = '';
  List<ChatConversationModel> _conversations = [];

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final token = UserProfileStore.instance.authToken;
      final data = await ChatApi.fetchConversations(token);
      if (!mounted) return;
      setState(() {
        _conversations = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load chats. Please try again.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBlue,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        centerTitle: true,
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
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      );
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
                  backgroundColor: AppColors.primaryBlue,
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
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.chat_bubble_outline, size: 64, color: Colors.black38),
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
    return GestureDetector(
      onTap: () async {
        final viewed =
            await Navigator.pushNamed(
                  context,
                  ChatConversationScreen.routeName,
                  arguments: conversation,
                )
                as bool?;

        if (viewed == true && conversation.unreadCount > 0) {
          final updatedConversations = List<ChatConversationModel>.from(
            _conversations,
          );
          updatedConversations[_conversations.indexOf(
            conversation,
          )] = ChatConversationModel(
            id: conversation.id,
            title: conversation.title,
            lastMessage: conversation.lastMessage,
            lastUpdated: conversation.lastUpdated,
            unreadCount: 0,
            participantName: conversation.participantName,
            participantImageUrl: conversation.participantImageUrl,
          );
          if (!mounted) return;
          setState(() {
            _conversations = updatedConversations;
          });
          // update shared unread notifier so navbar and other listeners refresh
          ChatUnreadNotifier.instance.refresh();
        }

        if (viewed == true) {
          await _loadConversations();
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.lightBlue,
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
                        color: AppColors.iconBlue,
                        fontWeight: FontWeight.w700,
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
                      color: Colors.black87,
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
                      color: AppColors.buttonBlue,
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
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    if (now.difference(time).inDays == 0) {
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
    return '${time.month}/${time.day}';
  }
}
