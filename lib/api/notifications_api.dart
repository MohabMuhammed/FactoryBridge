import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

// Notification model
class NotificationModel {
  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final String? type;
  final String? factoryId;
  final String? factoryName;
  final String? brandId;
  final String? brandName;
  final Map<String, dynamic>? data;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.isRead,
    this.type,
    this.factoryId,
    this.factoryName,
    this.brandId,
    this.brandName,
    this.data,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(json['data'] as Map<String, dynamic>)
        : null;

    // fix requestId
    if (data != null && data['requestId'] != null) {
      final rid = data['requestId'];
      data['requestId'] = (rid is Map ? rid['\$oid'] : rid).toString();
    }

    // fix orderId
    if (data != null && data['orderId'] != null) {
      final oid = data['orderId'];
      data['orderId'] = (oid is Map ? oid['\$oid'] : oid).toString();
    }

    // fix contractId
    if (data != null && data['contractId'] != null) {
      final cid = data['contractId'];
      data['contractId'] = (cid is Map ? cid['\$oid'] : cid).toString();
    }

    // fix notification id
    final rawId = json['_id'];
    final id = (rawId is Map ? rawId['\$oid'] : rawId ?? json['id'] ?? '').toString();

    return NotificationModel(
      id: id,
      title: json['title'] as String,
      message: json['message'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isRead: json['isRead'] as bool? ?? false,
      type: json['type'] as String?,
      factoryId: json['factoryId'] as String? ?? data?['factoryId']?.toString(),
      factoryName: json['factoryName'] as String? ?? data?['factoryName'] as String?,
      brandId: json['brandId'] as String? ?? data?['brandId']?.toString(),
      brandName: json['brandName'] as String? ?? data?['brandName'] as String?,
      data: data,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
      'type': type,
      'factoryId': factoryId,
      'factoryName': factoryName,
      'brandId': brandId,
      'brandName': brandName,
      'data': data,
    };
  }
}

class NotificationsApi {
  static Map<String, String> _headers(String? token) {
    final headers = {'Content-Type': 'application/json'};
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Future<List<NotificationModel>> fetchNotifications(
    String? token, {
    int page = 1,
    int limit = 20,
  }) async {
    final url = apiUri('notifications?page=$page&limit=$limit');
    final response = await http.get(url, headers: _headers(token));

    if (response.statusCode != 200) {
      throw Exception('Failed to load notifications: ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = body['data'] as List<dynamic>? ?? [];

    return data
        .map((item) => NotificationModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<bool> markAsRead(String notificationId, String? token) async {
    final url = apiUri('notifications/$notificationId/read');
    final response = await http.put(url, headers: _headers(token));

    if (response.statusCode != 200) {
      throw Exception('Failed to mark notification as read: ${response.statusCode}');
    }

    return true;
  }

  static Future<bool> markAllAsRead(String? token) async {
    final url = apiUri('notifications/mark-all-read');
    final response = await http.put(url, headers: _headers(token));

    if (response.statusCode != 200) {
      throw Exception('Failed to mark all notifications as read: ${response.statusCode}');
    }

    return true;
  }

  static Future<bool> deleteNotification(String notificationId, String? token) async {
    final url = apiUri('notifications/$notificationId');
    final response = await http.delete(url, headers: _headers(token));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete notification: ${response.statusCode}');
    }

    return true;
  }

  static Future<int> getUnreadCount(String? token) async {
    final url = apiUri('notifications/unread-count');
    final response = await http.get(url, headers: _headers(token));

    if (response.statusCode != 200) {
      throw Exception('Failed to get unread count: ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return body['count'] as int? ?? 0;
  }

  static Future<bool> updateSampleRequestStatus(
    String requestId,
    String status,
    String? token,
  ) async {
    print('URL: sample-requests/$requestId/status');
    final url = apiUri('sample-requests/$requestId/status');
    final response = await http.put(
      url,
      headers: _headers(token),
      body: jsonEncode({'status': status}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update request status: ${response.statusCode}');
    }

    return true;
  }
}