/// lib/api/api_service.dart
library;
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Change this based on your setup
  static const String baseUrl = 'http://10.0.2.2:5000/api'; // Android emulator
  // static const String baseUrl = 'http://localhost:5000/api'; // iOS simulator
  
  // Helper to get headers with token
  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Helper to save user data after login
  static Future<void> _saveUserData(Map<String, dynamic> userData, String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('userId', userData['id'].toString());
    await prefs.setString('userType', userData['userType']);
    await prefs.setString('userName', userData['name']);
    await prefs.setString('companyName', userData['companyName']);
  }

  // ============= AUTH ENDPOINTS =============
  
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await _saveUserData(data['user'], data['token']);
        return data;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Login failed');
      }
    } catch (e) {
      throw Exception('Connection error: ${e.toString()}');
    }
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(userData),
      );
      
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        await _saveUserData(data['user'], data['token']);
        return data;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Registration failed');
      }
    } catch (e) {
      throw Exception('Connection error: ${e.toString()}');
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey('token');
    } catch (e) {
      return false;
    }
  }

  static Future<String> getUserType() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('userType') ?? '';
    } catch (e) {
      return '';
    }
  }

  static Future<String> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('token') ?? '';
    } catch (e) {
      return '';
    }
  }

  // ============= PRODUCT ENDPOINTS =============

  static Future<List<dynamic>> getProducts({
    String? search,
    String? category,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (category != null) queryParams['category'] = category;
      if (minPrice != null) queryParams['minPrice'] = minPrice.toString();
      if (maxPrice != null) queryParams['maxPrice'] = maxPrice.toString();
      
      final uri = Uri.parse('$baseUrl/products').replace(queryParameters: queryParams);
      final response = await http.get(uri);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['products'] ?? [];
      } else {
        return [];
      }
    } catch (e) {
      print('Error getting products: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> getProductDetail(String productId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products/$productId'),
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      print('Error getting product detail: $e');
      return null;
    }
  }

  // ============= SEARCH =============

  static Future<Map<String, dynamic>> search(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/search?q=$query'),
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'results': {'products': [], 'factories': []}};
      }
    } catch (e) {
      print('Error searching: $e');
      return {'results': {'products': [], 'factories': []}};
    }
  }

  // ============= RECOMMENDATIONS =============

  static Future<List<dynamic>> getRecommendations() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/recommendations'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['recommendations'] ?? [];
      } else {
        return [];
      }
    } catch (e) {
      print('Error getting recommendations: $e');
      return [];
    }
  }

  static Future<List<dynamic>> getTrendingProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/recommendations/trending'),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['trending'] ?? [];
      } else {
        return [];
      }
    } catch (e) {
      print('Error getting trending: $e');
      return [];
    }
  }

  // ============= ORDERS =============

  static Future<Map<String, dynamic>?> createOrder(Map<String, dynamic> orderData) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/orders'),
        headers: headers,
        body: json.encode(orderData),
      );
      
      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Order failed');
      }
    } catch (e) {
      print('Error creating order: $e');
      return null;
    }
  }

  static Future<List<dynamic>> getMyOrders() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/orders'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['orders'] ?? [];
      } else {
        return [];
      }
    } catch (e) {
      print('Error getting orders: $e');
      return [];
    }
  }
}
}
