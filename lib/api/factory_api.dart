import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import '../profile_data_store.dart';
import '../models/review_model.dart';

double _parseFactoryRating(Map<String, dynamic> json) {
  final ratingValue =
      json['rating'] ??
      json['avgRating'] ??
      json['averageRating'] ??
      json['ratingAverage'] ??
      json['factoryRating'] ??
      json['average_rating'] ??
      json['rating_average'];

  if (ratingValue is num) return ratingValue.toDouble();
  if (ratingValue is String) return double.tryParse(ratingValue) ?? 0.0;
  if (ratingValue is Map<String, dynamic>) {
    for (final entry in ratingValue.entries) {
      final keyLower = entry.key.toString().toLowerCase();
      if (keyLower.contains('rating') || keyLower.contains('avg')) {
        final value = entry.value;
        if (value is num) return value.toDouble();
        if (value is String) return double.tryParse(value) ?? 0.0;
      }
    }
  }
  if (ratingValue is List) {
    for (final item in ratingValue) {
      if (item is num) return item.toDouble();
      if (item is String) {
        final parsed = double.tryParse(item);
        if (parsed != null && parsed > 0) return parsed;
      }
      if (item is Map<String, dynamic>) {
        for (final entry in item.entries) {
          final keyLower = entry.key.toString().toLowerCase();
          if (keyLower.contains('rating') || keyLower.contains('avg')) {
            final value = entry.value;
            if (value is num) return value.toDouble();
            if (value is String) return double.tryParse(value) ?? 0.0;
          }
        }
      }
    }
  }
  return 0.0;
}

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
      return null;
    }

    if (response.statusCode != 200) {
      throw Exception('Failed to load factory details: ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data =
        body['data'] as Map<String, dynamic>? ??
        body['factory'] as Map<String, dynamic>? ??
        body;
    return FactoryDetailModel.fromJson(data);
  }

  // Fetch current factory profile for the logged-in factory user
  static Future<FactoryDetailModel?> fetchCurrentFactoryProfile(
    String? token,
  ) async {
    final url = apiUri('factory/profile');
    final response = await http.get(url, headers: _headers(token));

    if (response.statusCode != 200) {
      return null;
    }

    debugPrint('Profile response: ${response.body}');

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data =
        body['data'] as Map<String, dynamic>? ??
        body['factory'] as Map<String, dynamic>? ??
        body;
    return FactoryDetailModel.fromJson(data);
  }

  // Fetch factory reviews
  static Future<List<ReviewModel>> fetchFactoryReviews(
    String factoryId,
    String? token,
  ) async {
    final url = apiUri('reviews/$factoryId');
    final response = await http.get(url, headers: _headers(token));

    if (response.statusCode != 200) {
      return [];
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final rawData = body['data'];
    if (rawData is! List) return [];

    return rawData
        .map((json) => ReviewModel.fromJson(json as Map<String, dynamic>))
        .toList();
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
  final List<String> mediaUrls;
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
    required this.mediaUrls,
    required this.isVerified,
    required this.verificationStatus,
    this.factoryProducts = const [],
  });

  factory FactoryDetailModel.fromJson(Map<String, dynamic> json) {
    return FactoryDetailModel(
      id:
          json['id'] as String? ??
          json['_id'] as String? ??
          json['factoryId'] as String? ??
          json['factory_id'] as String? ??
          '',
      name:
          json['name'] as String? ??
          json['factoryName'] as String? ??
          'Unknown Factory',
      mediaUrls: () {
        final media = json['media'] ?? json['mediaUrls'];
        if (media is List) return media.map((e) => e.toString()).toList();
        return <String>[];
      }(),
      description: json['description'] as String? ?? 'No description available',
      imageUrl: () {
        final media = json['media'] ?? json['mediaUrls'];
        if (media is List && media.isNotEmpty) return media[0].toString();
        return json['imageUrl'] as String? ?? json['logo'] as String? ?? '';
      }(),
      rating: _parseFactoryRating(json),
      reviewCount: json['reviewCount'] as int? ?? 0,
      location: json['location'] as String? ?? 'Location not specified',
      capabilities: () {
        final c = json['capabilities'];
        if (c is List) return c.map((e) => e.toString()).toList();
        if (c is String && c.isNotEmpty) return [c];
        return <String>[];
      }(),
      certifications: () {
        final c = json['certifications'];
        if (c is List) return c.map((e) => e.toString()).toList();
        if (c is String && c.isNotEmpty) return [c];
        return <String>[];
      }(),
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
