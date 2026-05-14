import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import '../profile_data_store.dart';

class FactoryProductApi {
  static Map<String, String> _headers(String? token) {
    final headers = {'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Fetch product options for a factory.
  /// Backend route should return a list of product option objects under `data`.
  static Future<List<FactoryProductOption>> fetchFactoryProducts(
    String factoryId,
    String? token,
  ) async {
    final url = apiUri('factory/$factoryId/products');
    final response = await http.get(url, headers: _headers(token));

    if (response.statusCode == 404) {
      return [];
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load factory products: ${response.statusCode}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = body['data'] as List<dynamic>?;
    if (data == null) {
      return [];
    }

    return data
        .map(
          (entry) => FactoryProductOption.fromJson(
            Map<String, dynamic>.from(entry as Map),
          ),
        )
        .toList();
  }

  /// Save or update factory product options.
  /// Backend should accept the list under `factoryProducts`.
  static Future<void> saveFactoryProducts(
    String factoryId,
    List<FactoryProductOption> products,
    String token,
  ) async {
    final url = apiUri('factory/$factoryId/products');
    final response = await http.put(
      url,
      headers: _headers(token),
      body: jsonEncode({
        'factoryProducts': products.map((e) => e.toJson()).toList(),
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        'Failed to save factory products: ${response.statusCode}',
      );
    }
  }
}
