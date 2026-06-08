import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class ContractApi {
  static Map<String, String> _headers(String token) {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // جيب الـ Contract بتاع Order معين
  static Future<Map<String, dynamic>> getContractByOrder(
    String orderId,
    String token,
  ) async {
    final url = apiUri('contracts/order/$orderId');
    final response = await http.get(url, headers: _headers(token));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return body;
    } else {
      throw Exception('Failed to load contract: ${response.statusCode}');
    }
  }

  // وافق على الـ Contract
  static Future<Map<String, dynamic>> approveContract(
    String contractId,
    String role, // 'brand' or 'factory'
    String token,
  ) async {
    final url = apiUri('contracts/$contractId/approve');
    final response = await http.put(
      url,
      headers: _headers(token),
      body: jsonEncode({'role': role}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to approve contract: ${response.statusCode}');
    }
  }

  // ارفض الـ Contract
  static Future<Map<String, dynamic>> rejectContract(
    String contractId,
    String token,
  ) async {
    final url = apiUri('contracts/$contractId/reject');
    final response = await http.put(
      url,
      headers: _headers(token),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to reject contract: ${response.statusCode}');
    }
  }
  // notify البrand إن الـ Contract active
  static Future<void> notifyBrand(
    String contractId,
    String token,
  ) async {
    final url = apiUri('contracts/$contractId/notify-brand');
    final response = await http.post(
      url,
      headers: _headers(token),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to notify brand: ${response.statusCode}');
    }
  }

}