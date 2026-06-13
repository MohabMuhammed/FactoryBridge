class ChatConversationModel {
  final String id;
  final String title;
  final String lastMessage;
  final DateTime lastUpdated;
  final int unreadCount;
  final String participantName;
  final String participantImageUrl;

  ChatConversationModel({
    required this.id,
    required this.title,
    required this.lastMessage,
    required this.lastUpdated,
    required this.unreadCount,
    required this.participantName,
    required this.participantImageUrl,
  });

  ChatConversationModel copyWith({
    String? participantName,
    String? participantImageUrl,
    String? title,
  }) {
    return ChatConversationModel(
      id: id,
      title: title ?? participantName ?? this.title,
      lastMessage: lastMessage,
      lastUpdated: lastUpdated,
      unreadCount: unreadCount,
      participantName: participantName ?? this.participantName,
      participantImageUrl: participantImageUrl ?? this.participantImageUrl,
    );
  }

  factory ChatConversationModel.fromJson(Map<String, dynamic> json) {
    final timestamp =
        json['lastUpdated'] ?? json['updatedAt'] ?? json['timestamp'];
    DateTime parsedTime;
    if (timestamp is String) {
      parsedTime = DateTime.tryParse(timestamp) ?? DateTime.now();
    } else if (timestamp is int) {
      parsedTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    } else {
      parsedTime = DateTime.now();
    }

    return ChatConversationModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      title:
          json['title'] as String? ??
          json['participantName'] as String? ??
          'Conversation',
      lastMessage:
          json['lastMessage'] as String? ?? json['message'] as String? ?? '',
      lastUpdated: parsedTime,
      unreadCount: json['unreadCount'] as int? ?? json['unread'] as int? ?? 0,
      participantName:
          json['participantName'] as String? ??
          json['name'] as String? ??
          'Unknown',
      participantImageUrl:
          json['participantImageUrl'] as String? ??
          json['avatar'] as String? ??
          '',
    );
  }
}

class ChatMessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime createdAt;
  final bool isMe;
  final String? attachmentUrl;
  final String? attachmentName;
  final String? attachmentType;

  ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.createdAt,
    required this.isMe,
    this.attachmentUrl,
    this.attachmentName,
    this.attachmentType,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final createdAtValue =
        json['createdAt'] ?? json['timestamp'] ?? json['sentAt'];
    DateTime parsedTime;
    if (createdAtValue is String) {
      parsedTime = DateTime.tryParse(createdAtValue) ?? DateTime.now();
    } else if (createdAtValue is int) {
      parsedTime = DateTime.fromMillisecondsSinceEpoch(createdAtValue);
    } else {
      parsedTime = DateTime.now();
    }

    final attachment = json['attachment'] as Map<String, dynamic>?;
    final url = attachment != null
        ? attachment['url'] as String? ?? attachment['path'] as String?
        : json['attachmentUrl'] as String? ??
              json['fileUrl'] as String? ??
              json['url'] as String?;
    final name = attachment != null
        ? attachment['name'] as String? ?? attachment['fileName'] as String?
        : json['attachmentName'] as String? ??
              json['fileName'] as String? ??
              json['name'] as String?;
    final type = attachment != null
        ? attachment['type'] as String? ?? attachment['mimeType'] as String?
        : json['attachmentType'] as String? ??
              json['mimeType'] as String? ??
              json['type'] as String?;

    return ChatMessageModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      senderId: json['senderId'] as String? ?? json['fromId'] as String? ?? '',
      senderName:
          json['senderName'] as String? ??
          json['fromName'] as String? ??
          'Unknown',
      text: json['text'] as String? ?? json['message'] as String? ?? '',
      createdAt: parsedTime,
      isMe: json['isMine'] as bool? ?? json['isMe'] as bool? ?? false,
      attachmentUrl: url,
      attachmentName: name,
      attachmentType: type,
    );
  }
}