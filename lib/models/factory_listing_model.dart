class FactoryListingModel {
  final String id;
  final String factoryName;
  final String description;
  final String location;
  final String productCategories;
  final String imageUrl; // أول صورة من الـ media array
  final double rating;
  final bool isBestSeller;
  final bool isTopDeal;

  FactoryListingModel({
    required this.id,
    required this.factoryName,
    required this.description,
    this.location = '',
    this.productCategories = '',
    required this.imageUrl,
    this.rating = 0.0,
    this.isBestSeller = false,
    this.isTopDeal = false,
  });

  // ✅ بيتحول من JSON الجاي من الـ Backend
  factory FactoryListingModel.fromJson(Map<String, dynamic> json) {
    // جيب أول صورة من الـ media array لو موجودة
    final media = json['media'];
    String imageUrl = '';
    if (media != null && media is List && media.isNotEmpty) {
      imageUrl = media[0].toString();
    }

    return FactoryListingModel(
      id: json['_id']?.toString() ?? '',
      factoryName: json['factoryName'] ?? '',
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      productCategories: json['productCategories'] ?? '',
      imageUrl: imageUrl,
      rating: (json['rating'] ?? 0.0).toDouble(),
      isBestSeller: json['isBestSeller'] ?? false,
      isTopDeal: json['isTopDeal'] ?? false,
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
    };
  }
}