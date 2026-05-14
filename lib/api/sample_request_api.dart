import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class SampleRequestApi {
  static Map<String, String> _headers(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  // البراند يبعت request
  static Future<void> createRequest({
    required String factoryId,
    required String productName,
    required int quantity,
    required String notes,
    Map<String, dynamic>? productOption,
    required String token,
  }) async {
    final url = apiUri('sample-requests');
    final body = {
      'factoryId': factoryId,
      'productName': productName,
      'quantity': quantity,
      'notes': notes,
      if (productOption != null) 'productOption': productOption,
    };
    final response = await http.post(
      url,
      headers: _headers(token),
      body: jsonEncode(body),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to send request: ${response.statusCode}');
    }
  }
}
