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

  static Future<List<ChatConversationModel>> fetchConversations(
    String? token,
  ) async {
    if (token == null || token.isEmpty) {
      return [];
    }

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

  static Future<List<ChatMessageModel>> fetchMessages(
    String chatId,
    String? token,
  ) async {
    if (token == null || token.isEmpty) {
      return [];
    }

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

  static Future<ChatMessageModel> sendMessage(
    String chatId,
    String message,
    String? token,
  ) async {
    if (token == null || token.isEmpty) {
      throw Exception('Unauthorized');
    }

    final url = apiUri('chats/$chatId/messages');
    final response = await http.post(
      url,
      headers: _headers(token),
      body: jsonEncode({'message': message}),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to send message: ${response.statusCode}');
    }

    final body = jsonDecode(response.body);
    final data = body is Map<String, dynamic>
        ? (body['data'] as Map<String, dynamic>?)
        : null;

    if (data == null) {
      throw Exception('Invalid message response');
    }

    return ChatMessageModel.fromJson(data);
  }

  static Future<ChatMessageModel> sendAttachment(
    String chatId,
    PlatformFile file,
    String? token,
  ) async {
    if (token == null || token.isEmpty) {
      throw Exception('Unauthorized');
    }

    if (file.path == null || file.path!.isEmpty) {
      throw Exception('Attachment path unavailable');
    }

    final url = apiUri('chats/$chatId/attachments');
    final request = http.MultipartRequest('POST', url)
      ..headers.addAll(_multipartHeaders(token));

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        file.path!,
        filename: file.name,
      ),
    );

    final streamedResponse = await request.send();
    final responseBody = await streamedResponse.stream.bytesToString();
    if (streamedResponse.statusCode != 200 &&
        streamedResponse.statusCode != 201) {
      throw Exception(
        'Failed to send attachment: ${streamedResponse.statusCode}',
      );
    }

    final body = jsonDecode(responseBody);
    final data = body is Map<String, dynamic>
        ? (body['data'] as Map<String, dynamic>?)
        : null;

    if (data == null) {
      throw Exception('Invalid attachment response');
    }

    return ChatMessageModel.fromJson(data);
  }
}
