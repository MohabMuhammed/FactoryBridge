import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import '../profile_data_store.dart';

class FactoryApi {
  static Map<String, String> _headers(String? token) {
    final headers = {'Content-Type': 'application/json'};
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // Fetch detailed factory information
  static Future<FactoryDetailModel?> fetchFactoryDetails(
    String factoryId,
    String? token,
  ) async {
    final url = apiUri('factory/$factoryId');
    final response = await http.get(url, headers: _headers(token));

    if (response.statusCode == 404) {
      return null; // Factory not found
    }

    if (response.statusCode != 200) {
      throw Exception('Failed to load factory details: ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>?;
    if (data != null) {
      return FactoryDetailModel.fromJson(data);
    }

    return null;
  }

  // Fetch factory reviews
  static Future<List<ReviewModel>> fetchFactoryReviews(
    String factoryId,
    String? token,
  ) async {
    // ✅ غير الـ URL ده
    final url = apiUri('reviews/$factoryId'); // مش factory/$factoryId/reviews
    final response = await http.get(url, headers: _headers(token));

    if (response.statusCode != 200) {
      throw Exception('Failed to load reviews: ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = body['data'] as List<dynamic>? ?? [];

    return data.map((json) => ReviewModel.fromJson(json)).toList();
  }

  // Submit a review (if needed in future)
  static Future<void> submitReview(
    String factoryId,
    double rating,
    String comment,
    String token,
  ) async {
    final url = apiUri('factory/$factoryId/reviews');
    final response = await http.post(
      url,
      headers: _headers(token),
      body: jsonEncode({'rating': rating, 'comment': comment}),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to submit review: ${response.statusCode}');
    }
  }
}

// Detailed factory model for the view page
class FactoryDetailModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final String location;
  final List<String> capabilities;
  final List<String> certifications;
  final List<String> mediaUrls; // ✅ تأكدي من وجود هذا السطر
  final bool isVerified;
  final String verificationStatus;
  final List<FactoryProductOption> factoryProducts;

  FactoryDetailModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.location,
    required this.capabilities,
    required this.certifications,
    required this.mediaUrls, // ✅ وهنا أيضاً
    required this.isVerified,
    required this.verificationStatus,
    this.factoryProducts = const [],
  });

  factory FactoryDetailModel.fromJson(Map<String, dynamic> json) {
    return FactoryDetailModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      name:
          json['name'] as String? ??
          json['factoryName'] as String? ??
          'Unknown Factory',
mediaUrls: () {
  final media = json['media'] ?? json['mediaUrls'];
  if (media is List) return media.map((e) => e.toString()).toList();
  return <String>[];
}(),      description: json['description'] as String? ?? 'No description available',
      imageUrl: () {
  final media = json['media'] ?? json['mediaUrls'];
  if (media is List && media.isNotEmpty) return media[0].toString();
  return json['imageUrl'] as String? ?? json['logo'] as String? ?? '';
}(),
      rating: (json['rating'] is num
          ? (json['rating'] as num).toDouble()
          : 0.0),
      reviewCount: json['reviewCount'] as int? ?? 0,
      location: json['location'] as String? ?? 'Location not specified',
      capabilities:
          (json['capabilities'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      certifications:
          (json['certifications'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      isVerified: json['isVerified'] as bool? ?? false,
      verificationStatus:
          json['verificationStatus'] as String? ?? 'Not verified',
      factoryProducts:
          (json['factoryProducts'] as List<dynamic>?)
              ?.map(
                (entry) => FactoryProductOption.fromJson(
                  Map<String, dynamic>.from(entry as Map),
                ),
              )
              .toList() ??
          [],
    );
  }
}

// Review model
class ReviewModel {
  final String id;
  final String userName;
  final double rating;
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      userName:
          json['userName'] as String? ??
          json['user']?['name'] as String? ??
          'Anonymous',
      rating: (json['rating'] is num
          ? (json['rating'] as num).toDouble()
          : 0.0),
      comment: json['comment'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
