import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class OrderRequest {
  final String factoryId;
  final String productName;
  final int quantity;
  final String? selectedSize;
  final String? selectedColor;
  final String? specifications;
  final String notes;
  final Map<String, dynamic> productData;

  OrderRequest({
    required this.factoryId,
    required this.productName,
    required this.quantity,
    this.selectedSize,
    this.selectedColor,
    this.specifications,
    required this.notes,
    required this.productData,
  });

  Map<String, dynamic> toJson() {
    return {
      'factoryId': factoryId,
      'productName': productName,
      'quantity': quantity,
      'selectedSize': selectedSize,
      'selectedColor': selectedColor,
      'specifications': specifications,
      'notes': notes,
      'productData': productData,
    };
  }
}

class OrderApi {
  static Map<String, String> _headers(String token) {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> createOrder(
    OrderRequest order,
    String token,
  ) async {
    final url = apiUri('orders/create');
    final response = await http.post(
      url,
      headers: _headers(token),
      body: jsonEncode(order.toJson()),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to create order: ${response.statusCode} - ${response.body}');
    }
  }

  static Future<List<Map<String, dynamic>>> getOrders(String token) async {
    final url = apiUri('orders/my-orders');
    final response = await http.get(url, headers: _headers(token));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final data = body['data'] as List<dynamic>;
      return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } else {
      throw Exception('Failed to load orders: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> getOrderDetails(
    String orderId,
    String token,
  ) async {
    final url = apiUri('orders/$orderId');
    final response = await http.get(url, headers: _headers(token));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return body['data'] as Map<String, dynamic>;
    } else {
      throw Exception('Failed to load order details: ${response.statusCode}');
    }
  }

  // ✅ الجديدة
  static Future<void> updateOrderStatus(
    String orderId,
    String status,
    String token,
  ) async {
    final url = apiUri('orders/$orderId/status');
    final response = await http.put(
      url,
      headers: _headers(token),
      body: jsonEncode({'status': status}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update order status: ${response.statusCode}');
    }
  }
  static Future<void> confirmDelivery(String orderId, String token) async {
  final res = await http.put(
    apiUri('orders/$orderId/confirm-delivery'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );
  if (res.statusCode != 200) throw Exception('Failed to confirm delivery');
}
}