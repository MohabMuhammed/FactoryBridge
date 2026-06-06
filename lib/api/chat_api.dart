import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import '../models/chat_models.dart';

class ChatApi {
  static Map<String, String> _headers(String? token) {
    final headers = {'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Map<String, String> _multipartHeaders(String? token) {
    final headers = <String, String>{};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // ✅ Create chatId from your userId + the other user's userId
  static String makeChatId(String myId, String otherId) {
    final ids = [myId, otherId]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  static Future<int> getTotalUnreadCount(String? token) async {
    final convos = await fetchConversations(token);
    return convos
        .where((c) => c.participantName != 'FactoryBridge Support')
        .fold<int>(0, (sum, c) => sum + c.unreadCount);
  }

  static Future<List<ChatConversationModel>> fetchConversations(
    String? token,
  ) async {
    if (token == null || token.isEmpty) return [];

    final url = apiUri('chats');
    final response = await http.get(url, headers: _headers(token));
    if (response.statusCode != 200) {
      throw Exception('Failed to load conversations: ${response.statusCode}');
    }

    final body = jsonDecode(response.body);
    final data = body is Map<String, dynamic>
        ? (body['data'] as List<dynamic>?) ?? []
        : body as List<dynamic>;

    return data
        .cast<Map<String, dynamic>>()
        .map(ChatConversationModel.fromJson)
        .toList();
  }

  // ✅ Fixed: calls chats/$chatId/messages
  static Future<List<ChatMessageModel>> fetchMessages(
    String chatId,
    String? token,
  ) async {
    if (token == null || token.isEmpty) return [];

    final url = apiUri('chats/$chatId/messages');
    final response = await http.get(url, headers: _headers(token));
    if (response.statusCode != 200) {
      throw Exception('Failed to load messages: ${response.statusCode}');
    }

    final body = jsonDecode(response.body);
    final data = body is Map<String, dynamic>
        ? (body['data'] as List<dynamic>?) ?? []
        : body as List<dynamic>;

    return data
        .cast<Map<String, dynamic>>()
        .map(ChatMessageModel.fromJson)
        .toList();
  }

  // ✅ No startConversation in the backend
  // Conversation starts automatically with the first message
  // This function now builds a ChatConversationModel locally without an API call
  static ChatConversationModel startConversationLocally({
    required String myId,
    required String otherId,
    required String otherName,
    required String otherImageUrl,
  }) {
    final chatId = makeChatId(myId, otherId);
    return ChatConversationModel.fromJson({
      'id': chatId,
      'title': otherName,
      'participantName': otherName,
      'participantImageUrl': otherImageUrl,
      'lastMessage': '',
      'lastUpdated': DateTime.now().toIso8601String(),
      'unreadCount': 0,
    });
  }

  // ✅ Fixed: sends 'message' not 'content'
  static Future<ChatMessageModel> sendMessage(
    String chatId,
    String content,
    String? token,
  ) async {
    if (token == null || token.isEmpty) throw Exception('Unauthorized');

    final url = apiUri('chats/$chatId/messages');
    final response = await http.post(
      url,
      headers: _headers(token),
      body: jsonEncode({'message': content}), // ✅ 'message' not 'content'
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to send message: ${response.statusCode}');
    }

    final body = jsonDecode(response.body);
    final data = body is Map<String, dynamic>
        ? (body['data'] as Map<String, dynamic>?) ?? {}
        : <String, dynamic>{};

    return ChatMessageModel.fromJson(data);
  }

  static Future<ChatMessageModel> sendAttachment(
    String chatId,
    PlatformFile file,
    String? token,
  ) async {
    if (token == null || token.isEmpty) throw Exception('Unauthorized');

    final url = apiUri('chats/$chatId/attachments');
    final request = http.MultipartRequest('POST', url)
      ..headers.addAll(_multipartHeaders(token))
      ..files.add(
        file.bytes != null
            ? http.MultipartFile.fromBytes(
                'file',
                file.bytes!,
                filename: file.name,
              )
            : await http.MultipartFile.fromPath('file', file.path!),
      );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to send attachment: ${response.statusCode}');
    }

    final body = jsonDecode(response.body);
    final data = body is Map<String, dynamic>
        ? (body['data'] as Map<String, dynamic>?) ?? {}
        : <String, dynamic>{};

    return ChatMessageModel.fromJson(data);
  }


  /// Delete a conversation by chatId. Returns true when deletion succeeded
  /// (HTTP 200/204). This is a safe no-op (returns false) when token is
  /// missing or on error so frontend can handle optimistic updates.
 static Future<ChatConversationModel> getOrCreateConversation({
    required String myId,
    required String otherId,
    required String otherName,
    required String otherImageUrl,
    String? token,
  }) async {
    final chatId = makeChatId(myId, otherId);

    try {
      final convos = await fetchConversations(token);
      final existing = convos.where((c) => c.id == chatId).firstOrNull;
      if (existing != null) return existing;
    } catch (_) {}

    try {
      await sendMessage(chatId, '👋', token);
    } catch (_) {}

    return startConversationLocally(
      myId: myId,
      otherId: otherId,
      otherName: otherName,
      otherImageUrl: otherImageUrl,
    );
  }


  static Future<bool> deleteConversation(String chatId, String? token) async {
    if (token == null || token.isEmpty) return false;

    try {
      final url = apiUri('chats/$chatId');
      final response = await http.delete(url, headers: _headers(token));
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (_) {
      return false;
    }
  }
}
