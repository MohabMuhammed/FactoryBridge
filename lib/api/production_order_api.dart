import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import '../models/production_order_model.dart';

class ProductionOrderApi {
  static Map<String, String> _headers(String token) {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Fetch accepted production orders/samples (active orders)
  static Future<List<ProductionOrderModel>> getAcceptedOrders(
    String token,
  ) async {
    final url = apiUri('factory/accepted-orders');
    final response = await http.get(url, headers: _headers(token));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final data = body['data'] as List<dynamic>? ?? [];
      return data
          .map(
            (item) =>
                ProductionOrderModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }

    if (response.statusCode == 404) {
      throw Exception(
        'Backend route not found: GET /factory/accepted-orders. The factory accepted orders endpoint is not implemented on the backend.',
      );
    }

    throw Exception('Failed to load accepted orders: ${response.statusCode}');
  }

  // Fetch orders that are out for delivery (pending delivery confirmation)
  static Future<List<ProductionOrderModel>> getDeliveringOrders(
    String token,
  ) async {
    final url = apiUri('factory/delivering-orders');
    final response = await http.get(url, headers: _headers(token));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final data = body['data'] as List<dynamic>? ?? [];
      return data
          .map(
            (item) =>
                ProductionOrderModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }

    if (response.statusCode == 404) {
      throw Exception(
        'Backend route not found: GET /factory/delivering-orders. The delivering orders endpoint is not implemented on the backend.',
      );
    }

    throw Exception('Failed to load delivering orders: ${response.statusCode}');
  }

  // Fetch completed orders (delivered/done)
  static Future<List<ProductionOrderModel>> getCompletedOrders(
    String token,
  ) async {
    final url = apiUri('factory/completed-orders');
    final response = await http.get(url, headers: _headers(token));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final data = body['data'] as List<dynamic>? ?? [];
      return data
          .map(
            (item) =>
                ProductionOrderModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }

    if (response.statusCode == 404) {
      throw Exception(
        'Backend route not found: GET /factory/completed-orders. The completed orders endpoint is not implemented on the backend.',
      );
    }

    throw Exception('Failed to load completed orders: ${response.statusCode}');
  }

  // Get recent production jobs (last 2 accepted tasks)
  static Future<List<ProductionOrderModel>> getRecentProductionJobs(
    String token,
  ) async {
    final url = apiUri('factory/recent-production-jobs?limit=2');
    final response = await http.get(url, headers: _headers(token));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final data = body['data'] as List<dynamic>? ?? [];
      return data
          .map(
            (item) =>
                ProductionOrderModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }

    if (response.statusCode == 404) {
      throw Exception(
        'Backend route not found: GET /factory/recent-production-jobs. The recent production jobs endpoint is not implemented on the backend.',
      );
    }

    throw Exception(
      'Failed to load recent production jobs: ${response.statusCode}',
    );
  }

  // Update order status
  static Future<void> updateOrderStatus(
    String orderId,
    String newStatus,
    String token,
  ) async {
    final url = apiUri('factory/orders/$orderId/status');
    final response = await http.put(
      url,
      headers: _headers(token),
      body: jsonEncode({'status': newStatus}),
    );
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to update order status: ${response.statusCode} - ${response.body}',
      );
    }
  }

  // Get available status options for an order (based on current status and brand payment)
  static Future<List<String>> getAvailableStatusOptions(
    String orderId,
    String token,
  ) async {
    final url = apiUri('factory/orders/$orderId/available-statuses');
    final response = await http.get(url, headers: _headers(token));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final data = body['data'] as List<dynamic>? ?? [];
      return data.map((item) => item.toString()).toList();
    } else {
      // Return default statuses based on logic if API fails
      return ['in_progress', 'waiting_delivery', 'out_for_delivery'];
    }
  }

  // Get order details
  static Future<ProductionOrderModel> getOrderDetails(
    String orderId,
    String token,
  ) async {
    final url = apiUri('factory/orders/$orderId');
    final response = await http.get(url, headers: _headers(token));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final data = body['data'] as Map<String, dynamic>;
      return ProductionOrderModel.fromJson(data);
    } else {
      throw Exception('Failed to load order details: ${response.statusCode}');
    }
  }
}
