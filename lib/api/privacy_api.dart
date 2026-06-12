// lib/api/privacy_api.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

class PrivacyApi {
  final String token;
  static const String _base = 'https://factorybridge-backend-production-5b48.up.railway.app/api';

  PrivacyApi(this.token);

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  Future<Map<String, dynamic>> getEmailVerificationStatus() async {
    final res = await http.get(
      Uri.parse('$_base/privacy/email-verification-status'),
      headers: _headers,
    );
    return _parse(res);
  }

  Future<Map<String, dynamic>> sendVerificationEmail() async {
    final res = await http.post(
      Uri.parse('$_base/privacy/send-verification-email'),
      headers: _headers,
    );
    return _parse(res);
  }

  Future<Map<String, dynamic>> deleteAccount() async {
    final res = await http.delete(
      Uri.parse('$_base/auth/delete-account'),
      headers: _headers,
    );
    return _parse(res);
  }

  Future<Map<String, dynamic>> getPrivacySettings() async {
    final res = await http.get(
      Uri.parse('$_base/privacy/settings'),
      headers: _headers,
    );
    final data = _parse(res);
    final settings = data['privacySettings'] as Map<String, dynamic>? ?? {};
    return settings;
  }

  Future<Map<String, dynamic>> updatePrivacySettings({
    bool?   hideContactInfo,
    String? profileVisibility,
    String? whoCanContact,
  }) async {
    final body = <String, dynamic>{};
    if (hideContactInfo   != null) body['hideContactInfo']   = hideContactInfo;
    if (profileVisibility != null) body['profileVisibility'] = profileVisibility;
    if (whoCanContact     != null) body['whoCanContact']     = whoCanContact;

    final res = await http.put(
      Uri.parse('$_base/privacy/settings'),
      headers: _headers,
      body: jsonEncode(body),
    );
    return _parse(res);
  }

  Future<List<Map<String, dynamic>>> getLoginActivity() async {
    final res = await http.get(
      Uri.parse('$_base/privacy/login-activity'),
      headers: _headers,
    );
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is List) return decoded.cast<Map<String, dynamic>>();
      if (decoded is Map) {
        final list = decoded['sessions'] as List<dynamic>? ?? [];
        return list.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getBlockedUsers() async {
    final res = await http.get(
      Uri.parse('$_base/privacy/blocked-users'),
      headers: _headers,
    );
    final data = _parse(res);
    final list = data['blockedUsers'] as List<dynamic>? ?? [];
    return list.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> unblockUser(String userId) async {
    final res = await http.delete(
      Uri.parse('$_base/privacy/block/$userId'),
      headers: _headers,
    );
    return _parse(res);
  }
Future<Map<String, dynamic>> reportProblem({
  required String reason,
  String description = '',
  String factoryName = '',
    String brandName = '',    // ← ضيف ده
  String orderId = '',
    String screenshotUrl = '',   // ← ضيفي السطر ده

}) async {
  final res = await http.post(
    Uri.parse('$_base/privacy/report'),
    headers: _headers,
    body: jsonEncode({
      'reason': reason,
      'description': description,
      if (factoryName.isNotEmpty) 'factoryName': factoryName,
      if (brandName.isNotEmpty) 'brandName': brandName,    // ← وده
      if (orderId.isNotEmpty) 'orderId': orderId,
      'screenshotUrl': screenshotUrl,
    }),
  );
  return _parse(res);
}

  Map<String, dynamic> _parse(http.Response res) {
    try {
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return {'message': 'Unexpected response from server'};
    }
  }
}