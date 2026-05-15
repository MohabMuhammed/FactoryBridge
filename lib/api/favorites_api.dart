import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import '../models/factory_listing_model.dart';
import 'package:image_picker/image_picker.dart'; // ✅ هذا هو السطر الناقص

class FavoritesApi {
  static Map<String, String> _headers(String? token) {
    final headers = {'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Future<List<FactoryListingModel>> fetchFavorites(String? token) async {
    if (token == null || token.isEmpty) {
      return [];
    }

    final url = apiUri('user/favorites');
    final response = await http.get(url, headers: _headers(token));

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch favorites: ${response.statusCode}');
    }

    final body = jsonDecode(response.body);
    final data = body is Map<String, dynamic>
        ? (body['data'] as List<dynamic>?) ?? []
        : body as List<dynamic>;

    return data
        .cast<Map<String, dynamic>>()
        .map(FactoryListingModel.fromJson)
        .toList();
  }

  static Future<void> addFavorite(String factoryId, String? token) async {
    if (token == null || token.isEmpty) {
      return;
    }

    final url = apiUri('user/favorites');
    final response = await http.post(
      url,
      headers: _headers(token),
      body: jsonEncode({'factoryId': factoryId}),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to add favorite: ${response.statusCode}');
    }
  }

  static Future<void> removeFavorite(String factoryId, String? token) async {
    if (token == null || token.isEmpty) {
      return;
    }

    final url = apiUri('user/favorites/$factoryId');
    final response = await http.delete(url, headers: _headers(token));

    if (response.statusCode != 200) {
      throw Exception('Failed to remove favorite: ${response.statusCode}');
    }
  }
  
}

// ... الأكواد القديمة بتاعة الـ fetchDetails ...

  // ✅ وظيفة رفع اللوجو الجديد (نقلناها هنا)
Future<String?> uploadFactoryLogo(XFile imageFile, String token) async {
    try {
      // اتأكدي إن الـ path ده بيطابق الـ Route اللي في الـ app.js عندك
      final url = apiUri('factoryProfile/profile'); 
      var request = http.MultipartRequest('PUT', url);

      request.headers.addAll({
        'Authorization': 'Bearer $token',
      });

      request.files.add(
        await http.MultipartFile.fromPath('logo', imageFile.path),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        return body['data']['logo'] as String?;
      } else {
        print('Upload failed: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error uploading logo: $e');
      return null;
    }
  }
