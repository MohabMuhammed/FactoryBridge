import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'constants/colors.dart';
import 'api/chat_api.dart';
import 'models/chat_models.dart';
import 'profile_data_store.dart';
import 'services/chat_unread_notifier.dart';
import 'package:url_launcher/url_launcher.dart';
import 'services/safe_state_mixin.dart';

const String kSocketUrl =
    'https://factorybridge-backend-production-5b48.up.railway.app';

class ChatConversationScreen extends StatefulWidget {
  static const routeName = '/chat-conversation';
  final ChatConversationModel conversation;

  const ChatConversationScreen({super.key, required this.conversation});

  @override
  State<ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen>
    with SafeStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isLoading = true;
  String _error = '';
  List<ChatMessageModel> _messages = [];
  bool _isSending = false;
  bool _isOtherTyping = false;
  bool _isDisposed = false;
  bool _hasUnreadMessages = false;
  int _initialUnreadCount = 0;
  bool _socketConnected = false;
  Completer<void>? _socketConnectedCompleter;

  // Pending attachment
  PlatformFile? _pendingAttachment;

  late io.Socket _socket;

  @override
  void initState() {
    super.initState();
    _initialUnreadCount = widget.conversation.unreadCount;
    _hasUnreadMessages = _initialUnreadCount > 0;
    _loadMessages();
    _connectSocket();
  }

  Future<bool> _handleWillPop() async {
    if (_initialUnreadCount > 0) {
      Navigator.of(context).pop(true);
      return false;
    }
    return true;
  }

  void _connectSocket() {
    final myId = UserProfileStore.instance.userId ?? '';

    _socket = io.io(kSocketUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
    });

    _socket.onConnect((_) {
      if (_isDisposed || !mounted) return;
      _socketConnected = true;
      _socketConnectedCompleter?.complete();
      _socketConnectedCompleter = null;
      _socket.emit('join_room', myId);
    });

    _socket.onDisconnect((_) {
      if (_isDisposed || !mounted) return;
      _socketConnected = false;
    });

    _socket.on('receive_message', (data) async {
      if (_isDisposed || !mounted) return;
      final senderId = data['senderId']?.toString() ?? '';
      final myUserId = UserProfileStore.instance.userId ?? '';
      if (senderId == myUserId) return;
      final parts = widget.conversation.id.split('_');
      if (!parts.contains(senderId)) return;
      final msg = ChatMessageModel(
        id: data['_id']?.toString() ?? DateTime.now().toString(),
        senderId: senderId,
        senderName: senderId == myUserId ? 'Me' : 'Other',
        text: data['message']?.toString() ?? '',
        createdAt: DateTime.now(),
        isMe: senderId == myUserId,
      );
      safeSetState(() {
        _messages.add(msg);
        _isOtherTyping = false;
      });
      _scrollToBottom();
      await ChatUnreadNotifier.instance.markConversationRead(
        widget.conversation.id,
        1,
      );
    });

    _socket.on('typing', (data) {
      if (_isDisposed || !mounted) return;
      final senderId = data['senderId']?.toString() ?? '';
      final myUserId = UserProfileStore.instance.userId ?? '';
      if (senderId != myUserId) {
        safeSetState(() => _isOtherTyping = true);
        _scrollToBottom();
      }
    });

    _socket.on('stop_typing', (data) {
      if (_isDisposed || !mounted) return;
      safeSetState(() => _isOtherTyping = false);
    });
  }

  Future<bool> _waitForSocketConnection({
    Duration timeout = const Duration(seconds: 2),
  }) async {
    if (_socket.connected) {
      _socketConnected = true;
      return true;
    }
    if (_socketConnectedCompleter == null) {
      _socketConnectedCompleter = Completer<void>();
    }
    _socket.connect();
    try {
      await _socketConnectedCompleter!.future.timeout(timeout);
      return _socketConnected;
    } catch (_) {
      return _socket.connected;
    } finally {
      _socketConnectedCompleter = null;
    }
  }

  Future<void> _loadMessages() async {
    safeSetState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final token = UserProfileStore.instance.authToken;
      final data = await ChatApi.fetchMessages(widget.conversation.id, token);
      if (!mounted) return;
      safeSetState(() {
        _messages = data;
        _isLoading = false;
      });
      _scrollToBottom();
      if (_hasUnreadMessages) {
        _hasUnreadMessages = false;
        await ChatUnreadNotifier.instance.markConversationRead(
          widget.conversation.id,
          _initialUnreadCount,
        );
      }
    } catch (e) {
      if (!mounted) return;
      final is404 = e.toString().contains('404');
      safeSetState(() {
        _messages = [];
        _isLoading = false;
        _error = is404 ? '' : 'Unable to load conversation. Please try again.';
      });
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    final hasAttachment = _pendingAttachment != null;

    if ((text.isEmpty && !hasAttachment) || _isSending) return;

    final myId = UserProfileStore.instance.userId ?? '';
    final chatIdParts = widget.conversation.id.split('_');
    final receiverId = chatIdParts.length == 2
        ? (chatIdParts[0] == myId ? chatIdParts[1] : chatIdParts[0])
        : 'ai';

    safeSetState(() {
      _isSending = true;
    });

    try {
      // Send attachment first if exists
      if (hasAttachment) {
        final token = UserProfileStore.instance.authToken;
        final newMessage = await ChatApi.sendAttachment(
          widget.conversation.id,
          _pendingAttachment!,
          token,
        );
        if (!mounted) return;
        safeSetState(() {
          _messages.add(newMessage);
        });
        _scrollToBottom();
      }

      // Send text message if not empty
      if (text.isNotEmpty) {
        final localMsg = ChatMessageModel(
          id: DateTime.now().toString(),
          senderId: myId,
          senderName: 'Me',
          text: text,
          createdAt: DateTime.now(),
          isMe: true,
        );

        safeSetState(() {
          _messages.add(localMsg);
          _messageController.clear();
        });
        _scrollToBottom();

        if (await _waitForSocketConnection()) {
          _socket.emit('send_message', {
            'senderId': myId,
            'receiverId': receiverId,
            'message': text,
          });
        } else {
          final token = UserProfileStore.instance.authToken;
          await ChatApi.sendMessage(widget.conversation.id, text, token);
        }
      }

      // Clear pending attachment
      safeSetState(() {
        _pendingAttachment = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to send message.')));
    } finally {
      if (!mounted) return;
      safeSetState(() => _isSending = false);
    }
  }

  // ============================================================
  // Attachment picker - 3 options
  // ============================================================
  Future<void> _pickAttachment() async {
    if (_isSending) return;

    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Photo ──────────────────────────────────────────
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.purple[100],
                  child: const Icon(Icons.image, color: Colors.purple),
                ),
                title: const Text(
                  'Photo',
                  style: TextStyle(fontFamily: 'Crimson', fontSize: 16),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final result = await FilePicker.platform.pickFiles(
                    type: FileType.image,
                    allowMultiple: false,
                    withData: true,
                  );
                  if (result != null && result.files.isNotEmpty) {
                    await _sendAttachment(result.files.first);
                  }
                },
              ),

              // ── File ───────────────────────────────────────────
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue[100],
                  child: const Icon(
                    Icons.insert_drive_file,
                    color: Colors.blue,
                  ),
                ),
                title: const Text(
                  'File',
                  style: TextStyle(fontFamily: 'Crimson', fontSize: 16),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final result = await FilePicker.platform.pickFiles(
                    type: FileType.any,
                    allowMultiple: false,
                    withData: true, // ✅
                  );
                  if (result != null && result.files.isNotEmpty) {
                    await _sendAttachment(result.files.first);
                  }
                },
              ),

              // ── Location ───────────────────────────────────────
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.green[100],
                  child: const Icon(Icons.location_on, color: Colors.green),
                ),
                title: const Text(
                  'Location',
                  style: TextStyle(fontFamily: 'Crimson', fontSize: 16),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  await _sendLocation();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendAttachment(PlatformFile file) async {
    // Store attachment to be sent with message (verification step)
    safeSetState(() {
      _pendingAttachment = file;
    });
  }

  void _clearPendingAttachment() {
    safeSetState(() {
      _pendingAttachment = null;
    });
  }

  // ============================================================
  // Location
  // ============================================================
  Future<void> _sendLocation() async {
    try {
      // 1. تأكدي من الـ permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Location permission denied.')),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Location permission permanently denied. Please enable it from settings.',
              ),
            ),
          );
        }
        return;
      }

      // 2. جيبي الـ location
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final lat = position.latitude;
      final lng = position.longitude;
      final locationText = '📍 Location: https://maps.google.com/?q=$lat,$lng';

      // Show location preview in UI before sending (verification step)
      safeSetState(() {
        _messageController.text = locationText;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to get location.')));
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
    _isDisposed = true;
    _socket.off('receive_message');
    _socket.off('typing');
    _socket.off('stop_typing');
    _socket.off('connect');
    _socket.off('disconnect');
    _socket.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _handleWillPop,
      child: Scaffold(
        backgroundColor: AppColors.lightBackground,
        appBar: AppBar(
          backgroundColor: AppColors.primaryBlue,
          centerTitle: true,
          title: Text(
            widget.conversation.participantName,
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        body: Column(
          children: [
            Expanded(child: _buildConversationBody()),
            _buildMessageInput(),
          ],
        ),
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
    final isLocation = message.text.startsWith('📍 Location:');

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
            // ✅ Location bubble
            if (isLocation)
              GestureDetector(
                onTap: () async {
                  final uri = Uri.parse(
                    message.text.replaceFirst('📍 Location: ', '').trim(),
                  );
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isMe ? Colors.white24 : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on,
                        color: isMe ? Colors.white : Colors.green,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Shared Location\nTap to open map',
                        style: TextStyle(
                          fontFamily: 'Crimson',
                          fontSize: 13,
                          color: isMe ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (message.text.isNotEmpty && message.attachmentName == null)
              Text(
                message.text,
                style: TextStyle(
                  color: isMe ? Colors.white : const Color(0xFF2D3142),
                  fontSize: 15,
                  fontFamily: 'Crimson',
                ),
              )
            else if (message.text.isNotEmpty &&
                message.attachmentName != null &&
                !(message.attachmentType?.toLowerCase().contains('image') ??
                    false) &&
                !RegExp(
                  r'\.(jpg|jpeg|png|gif)$',
                ).hasMatch(message.attachmentName ?? ''))
              Text(
                message.text,
                style: TextStyle(
                  color: isMe ? Colors.white : const Color(0xFF2D3142),
                  fontSize: 15,
                  fontFamily: 'Crimson',
                ),
              ),
            if (message.attachmentName != null) ...[
              if (message.text.isNotEmpty &&
                  !(message.attachmentType?.toLowerCase().contains('image') ??
                      false) &&
                  !RegExp(
                    r'\.(jpg|jpeg|png|gif)$',
                  ).hasMatch(message.attachmentName ?? ''))
                const SizedBox(height: 8),
              _buildAttachmentPreview(message, isMe),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentPreview(ChatMessageModel message, bool isMe) {
    final isImage =
        (message.attachmentType?.toLowerCase().contains('image') ?? false) ||
        (message.attachmentName?.toLowerCase().endsWith('.jpg') ?? false) ||
        (message.attachmentName?.toLowerCase().endsWith('.jpeg') ?? false) ||
        (message.attachmentName?.toLowerCase().endsWith('.png') ?? false) ||
        (message.attachmentName?.toLowerCase().endsWith('.gif') ?? false);

    final attachmentUrl = message.attachmentUrl;
    return Container(
      constraints: isImage
          ? const BoxConstraints(maxWidth: 280)
          : BoxConstraints(maxWidth: 220),
      padding: isImage ? const EdgeInsets.all(0) : const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isImage
            ? Colors.transparent
            : (isMe ? Colors.white24 : Colors.white),
        borderRadius: BorderRadius.circular(isImage ? 12 : 14),
      ),
      child: Column(
        crossAxisAlignment: isMe
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          if (isImage && attachmentUrl != null)
            GestureDetector(
              onTap: () async {
                final uri = Uri.parse(attachmentUrl);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  attachmentUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 200,
                    width: 220,
                    color: Colors.grey.shade200,
                    child: const Icon(
                      Icons.broken_image,
                      size: 40,
                      color: Colors.black38,
                    ),
                  ),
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
          if (!isImage) ...[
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
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    final hasAttachment = _pendingAttachment != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pending attachment preview
        if (hasAttachment)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(child: _buildPendingAttachmentPreview()),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _clearPendingAttachment,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      Icons.close,
                      size: 18,
                      color: Colors.red.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              IconButton(
                onPressed: _isSending ? null : _pickAttachment,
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
                onTap: _isSending ? null : _sendMessage,
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: _isSending
                      ? Colors.grey
                      : AppColors.buttonBlue,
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
        ),
      ],
    );
  }

  Widget _buildPendingAttachmentPreview() {
    if (_pendingAttachment == null) return const SizedBox.shrink();

    final file = _pendingAttachment!;
    final isImage = RegExp(
      r'\.(jpg|jpeg|png|gif)$',
    ).hasMatch(file.name.toLowerCase());

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          if (isImage && file.bytes != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(
                file.bytes!,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
              ),
            )
          else
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.attach_file, color: Colors.blue.shade600),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  isImage ? 'Image' : 'File',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();
  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SafeStateMixin, SingleTickerProviderStateMixin {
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
