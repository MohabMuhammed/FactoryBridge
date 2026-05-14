import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class ReviewApi {
  // Submit a new review
  static Future<void> submitReview({
    required String factoryId,
    required double rating,
    required String comment,
    required String userName,
    required String token,
  }) async {
    final url = apiUri('reviews');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'factoryId': factoryId,
        'rating': rating,
        'comment': comment,
        'userName': userName,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to submit review: ${response.statusCode}');
    }
  }
}