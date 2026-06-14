double _parseRatingValue(dynamic ratingValue) {
  if (ratingValue is num) return ratingValue.toDouble();
  if (ratingValue is String) return double.tryParse(ratingValue) ?? 0.0;
  return 0.0;
}

double _parseFactoryRating(Map<String, dynamic> json) {
  const ratingKeys = [
    'rating',
    'avgRating',
    'averageRating',
    'ratingAverage',
    'factoryRating',
    'average_rating',
    'rating_average',
  ];

  for (final key in ratingKeys) {
    final parsed = _parseRatingValue(json[key]);
    if (parsed > 0 && parsed <= 5) return parsed;
  }

  for (final entry in json.entries) {
    final keyLower = entry.key.toString().toLowerCase();
    final value = entry.value;

    if (keyLower.contains('rating') || keyLower.contains('avg')) {
      final parsed = _parseRatingValue(value);
      if (parsed > 0 && parsed <= 5) return parsed;
    }

    if (value is Map<String, dynamic>) {
      final parsed = _parseFactoryRating(value);
      if (parsed > 0 && parsed <= 5) return parsed;
    } else if (value is List) {
      for (final item in value) {
        if (item is Map<String, dynamic>) {
          final parsed = _parseFactoryRating(item);
          if (parsed > 0 && parsed <= 5) return parsed;
        } else {
          final parsed = _parseRatingValue(item);
          if (parsed > 0 && parsed <= 5) return parsed;
        }
      }
    }
  }

  return 0.0;
}

class FactoryListingModel {
  final String id;
  final String factoryName;
  final String logo; // ✅ add this line
  final String description;
  final String location;
  final String productCategories;
  final String imageUrl; // first image from the media array
  final double rating;
  final bool isBestSeller;
  final bool isTopDeal;
  final String productionCapacity;
  final String certifications;
  final String machinery;
  final List<String> mediaUrls;
  final String userId; // ← add this

  FactoryListingModel({
    required this.id,
    required this.userId,
    required this.factoryName,
    required this.description,
    this.logo = '',
    this.location = '',
    this.productCategories = '',
    required this.imageUrl,
    this.rating = 0.0,
    this.isBestSeller = false,
    this.isTopDeal = false,
    this.productionCapacity = '',
    this.certifications = '',
    this.machinery = '',
    this.mediaUrls = const [],
  });

  // ✅ Converted from JSON returned by the backend
  factory FactoryListingModel.fromJson(Map<String, dynamic> json) {
    // Get the first image from the media array if present
    final media = json['media'];
    String imageUrl = '';
    List<String> mediaUrls = [];
    if (media != null && media is List) {
      mediaUrls = media.map((e) => e.toString()).toList();
      if (mediaUrls.isNotEmpty) {
        imageUrl = mediaUrls[0];
      }
    }

    return FactoryListingModel(
      id: json['_id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '', // ← add this
      factoryName: json['factoryName'] ?? '',
      logo:
          json['logo'] as String? ??
          '', // ✅ reads the 'logo' field from the JSON
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      productCategories: json['productCategories'] ?? '',
      imageUrl: imageUrl,
      rating: _parseFactoryRating(json),
      isBestSeller: json['isBestSeller'] ?? false,
      isTopDeal: json['isTopDeal'] ?? false,
      productionCapacity: json['productionCapacity'] ?? '',
      certifications: json['certifications'] ?? '',
      machinery: json['machinery'] ?? '',
      mediaUrls: mediaUrls,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'factoryName': factoryName,
      'description': description,
      'location': location,
      'productCategories': productCategories,
      'imageUrl': imageUrl,
      'rating': rating,
      'isBestSeller': isBestSeller,
      'isTopDeal': isTopDeal,
      'productionCapacity': productionCapacity,
      'certifications': certifications,
      'machinery': machinery,
      'mediaUrls': mediaUrls,
    };
  }
}
