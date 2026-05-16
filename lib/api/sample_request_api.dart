import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class SampleRequestModel {
  final String id;
  final String productName;
  final int quantity;
  final String? notes;
  final Map<String, dynamic>? productOption;
  final String status;
  final DateTime createdAt;
  final String? brandName;

  SampleRequestModel({
    required this.id,
    required this.productName,
    required this.quantity,
    this.notes,
    this.productOption,
    required this.status,
    required this.createdAt,
    this.brandName,
  });

  factory SampleRequestModel.fromJson(Map<String, dynamic> json) {
    final brandData = json['brandId'];
    String? brandName;
    if (brandData is Map<String, dynamic>) {
      brandName = brandData['businessName'] as String? ??
          brandData['username'] as String?;
    }
    return SampleRequestModel(
      id: json['_id'] as String? ?? json['id'] as String,
      productName: json['productName'] as String,
      quantity: (json['quantity'] as num).toInt(),
      notes: json['notes'] as String?,
      productOption: json['productOption'] as Map<String, dynamic>?,
      status: json['status'] as String? ?? 'pending',
      createdAt: DateTime.parse(json['createdAt'] as String),
      brandName: brandName,
    );
  }
}

class SampleRequestApi {
  static Map<String, String> _headers(String? token) {
    final h = <String, String>{'Content-Type': 'application/json'};
    if (token != null) h['Authorization'] = 'Bearer $token';
    return h;
  }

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

  static Future<List<SampleRequestModel>> fetchPendingRequests(
    String? token,
  ) async {
    final url = apiUri('sample-requests?status=pending');
    final response = await http.get(url, headers: _headers(token));
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch requests: ${response.statusCode}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = body['data'] as List<dynamic>? ?? [];
    return data
        .map((item) => SampleRequestModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
