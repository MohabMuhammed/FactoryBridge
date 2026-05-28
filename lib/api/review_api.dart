import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import '../models/review_model.dart';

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

  // Delete an existing review
  static Future<void> deleteReview({
    required String reviewId,
    required String token,
  }) async {
    final url = apiUri('reviews/$reviewId');
    final response = await http.delete(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete review: ${response.statusCode}');
    }
  }

  // Update an existing review
  static Future<void> updateReview({
    required String reviewId,
    required double rating,
    required String comment,
    required String token,
  }) async {
    final url = apiUri('reviews/$reviewId');
    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'rating': rating, 'comment': comment}),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to update review: ${response.statusCode}');
    }
  }

  // Fetch all reviews for a specific factory
  static Future<List<ReviewModel>> fetchFactoryReviews(
    String factoryId,
    String? token,
  ) async {
    final url = apiUri('reviews/$factoryId');
    final headers = {'Content-Type': 'application/json'};
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    final response = await http.get(url, headers: headers);

    if (response.statusCode != 200) {
      throw Exception('Failed to load reviews: ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = body['data'] as List<dynamic>? ?? [];

    return data.map((json) => ReviewModel.fromJson(json)).toList();
  }
}
