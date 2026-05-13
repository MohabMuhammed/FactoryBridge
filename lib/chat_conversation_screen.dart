import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'constants/colors.dart';
import 'api/chat_api.dart';
import 'models/chat_models.dart';
import 'profile_data_store.dart';

const String kSocketUrl =
    'https://factorybridge-backend-production-5b48.up.railway.app';

class ChatConversationScreen extends StatefulWidget {
  static const routeName = '/chat-conversation';
  final ChatConversationModel conversation;

  const ChatConversationScreen({super.key, required this.conversation});

  @override
  State<ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isLoading = true;
  String _error = '';
  List<ChatMessageModel> _messages = [];
  bool _isSending = false;
  bool _isOtherTyping = false;

  late IO.Socket _socket;
  bool _socketConnected = false;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _connectSocket();
  }

  // ============================================================
  // Socket
  // ============================================================
  void _connectSocket() {
    final myId = UserProfileStore.instance.userId ?? '';

    _socket = IO.io(kSocketUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
    });

    _socket.onConnect((_) {
      if (!mounted) return;
      setState(() => _socketConnected = true);
      // انضم لـ room بالـ userId بتاعك
      _socket.emit('join_room', myId);
    });

    _socket.onDisconnect((_) {
      if (!mounted) return;
      setState(() => _socketConnected = false);
    });

    // استقبال رسالة جديدة
    _socket.on('receive_message', (data) {
      if (!mounted) return;
      final senderId = data['senderId']?.toString() ?? '';
      final myUserId = UserProfileStore.instance.userId ?? '';

      // تأكد الرسالة دي بتاعت المحادثة دي
      final parts = widget.conversation.id.split('_');
      if (!parts.contains(senderId) && senderId != myUserId) return;

      final msg = ChatMessageModel(
        id: data['_id']?.toString() ?? DateTime.now().toString(),
        senderId: senderId,
        senderName: senderId == myUserId ? 'Me' : 'Other',
        text: data['message']?.toString() ?? '',
        createdAt: DateTime.now(),
        isMe: senderId == myUserId,
      );

      setState(() {
        _messages.add(msg);
        _isOtherTyping = false;
      });
      _scrollToBottom();
    });

    // مؤشر typing
    _socket.on('typing', (data) {
      if (!mounted) return;
      final senderId = data['senderId']?.toString() ?? '';
      final myUserId = UserProfileStore.instance.userId ?? '';
      if (senderId != myUserId) {
        setState(() => _isOtherTyping = true);
        _scrollToBottom();
      }
    });

    _socket.on('stop_typing', (data) {
      if (!mounted) return;
      setState(() => _isOtherTyping = false);
    });
  }

  // ============================================================
  // Load messages
  // ============================================================
  Future<void> _loadMessages() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final token = UserProfileStore.instance.authToken;
      final data = await ChatApi.fetchMessages(widget.conversation.id, token);
      if (!mounted) return;
      setState(() {
        _messages = data;
        _isLoading = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      final is404 = e.toString().contains('404');
      setState(() {
        _messages = [];
        _isLoading = false;
        _error = is404 ? '' : 'Unable to load conversation. Please try again.';
      });
    }
  }

  // ============================================================
  // Send message
  // ============================================================
  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    final myId = UserProfileStore.instance.userId ?? '';
    final parts = widget.conversation.id.split('_');
    final receiverId = parts.firstWhere((p) => p != myId, orElse: () => '');

    // أضف الرسالة محلياً فوراً
    final localMsg = ChatMessageModel(
      id: DateTime.now().toString(),
      senderId: myId,
      senderName: 'Me',
      text: text,
      createdAt: DateTime.now(),
      isMe: true,
    );

    setState(() {
      _messages.add(localMsg);
      _messageController.clear();
      _isSending = true;
    });
    _scrollToBottom();

    // ابعت عبر Socket (real-time)
    if (_socketConnected) {
      _socket.emit('send_message', {
        'senderId': myId,
        'receiverId': receiverId,
        'message': text,
      });
    }

    // ابعت عبر HTTP (للحفظ في الـ database)
    try {
      final token = UserProfileStore.instance.authToken;
      await ChatApi.sendMessage(widget.conversation.id, text, token);
    } catch (_) {}

    if (!mounted) return;
    setState(() => _isSending = false);
  }

  // ============================================================
  // Attachment
  // ============================================================
  Future<void> _pickAttachment() async {
    if (_isSending) return;

    final result = await FilePicker.pickFiles(
      type: FileType.any,
      allowMultiple: false,
      withReadStream: true,
    );
    if (result == null || result.files.isEmpty) return;

    await _sendAttachment(result.files.first);
  }

  Future<void> _sendAttachment(PlatformFile file) async {
    setState(() => _isSending = true);

    try {
      final token = UserProfileStore.instance.authToken;
      final newMessage = await ChatApi.sendAttachment(
        widget.conversation.id,
        file,
        token,
      );
      if (!mounted) return;
      setState(() {
        _messages.add(newMessage);
        _isSending = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to send attachment.')),
      );
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _socket.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ============================================================
  // Build
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBlue,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        centerTitle: true,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              widget.conversation.participantName,
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: _socketConnected ? Colors.greenAccent : Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  _socketConnected ? 'Online' : 'Offline',
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(child: _buildConversationBody()),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildConversationBody() {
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
                onPressed: _loadMessages,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: _messages.isEmpty && !_isOtherTyping
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 64,
                    color: Colors.black38,
                  ),
                  SizedBox(height: 14),
                  Text(
                    'Send a message to start the conversation.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      color: Colors.black54,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              itemCount: _messages.length + (_isOtherTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (_isOtherTyping && index == _messages.length) {
                  return const _TypingBubble();
                }
                return _buildMessageBubble(_messages[index]);
              },
            ),
    );
  }

  Widget _buildMessageBubble(ChatMessageModel message) {
    final isMe = message.isMe;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isMe ? AppColors.buttonBlue : const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 18),
          ),
        ),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (message.text.isNotEmpty)
              Text(
                message.text,
                style: TextStyle(
                  color: isMe ? Colors.white : const Color(0xFF2D3142),
                  fontSize: 15,
                  fontFamily: 'Crimson',
                ),
              ),
            if (message.attachmentName != null) ...[
              if (message.text.isNotEmpty) const SizedBox(height: 8),
              _buildAttachmentPreview(message, isMe),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentPreview(ChatMessageModel message, bool isMe) {
    final isImage =
        message.attachmentType?.toLowerCase().contains('image') ?? false;
    final attachmentUrl = message.attachmentUrl;
    return Container(
      width: 220,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isMe ? Colors.white24 : Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: isMe
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          if (isImage && attachmentUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                attachmentUrl,
                height: 120,
                width: 200,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.broken_image,
                  size: 40,
                  color: Colors.black38,
                ),
              ),
            )
          else
            Row(
              children: [
                const Icon(
                  Icons.attach_file,
                  size: 18,
                  color: AppColors.iconBlue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message.attachmentName ?? 'Attachment',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 6),
          Text(
            message.attachmentType ?? 'File',
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontSize: 11,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          IconButton(
            onPressed: _pickAttachment,
            icon: const Icon(Icons.attach_file, color: AppColors.iconBlue),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(30),
              ),
              child: TextField(
                controller: _messageController,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                decoration: const InputDecoration(
                  hintText: 'Type your message...',
                  hintStyle: TextStyle(fontFamily: 'Crimson'),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _sendMessage,
            child: CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.buttonBlue,
              child: _isSending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Typing indicator (3 dots animation)
// ============================================================
class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: const BoxDecoration(
          color: Color(0xFFF2F2F2),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomRight: Radius.circular(18),
          ),
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                final t = (_controller.value + i * 0.2) % 1.0;
                final scale = 0.6 + (t < 0.5 ? t : 1 - t) * 0.8;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF2D3142),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}
