class FactoryListingModel {
  final String id;
  final String factoryName;
  final String logo; // ✅ ضيفي السطر ده
  final String description;
  final String location;
  final String productCategories;
  final String imageUrl; // أول صورة من الـ media array
  final double rating;
  final bool isBestSeller;
  final bool isTopDeal;
  final String productionCapacity;
  final String certifications;
  final String machinery;
  final List<String> mediaUrls;
  final String userId; // ← أضيف ده

  FactoryListingModel({
<<<<<<< HEAD
     required this.id,
    required this.userId, 
    required this.logo, // ✅ ضيفيه هنا
=======
    required this.id,
    required this.userId,
>>>>>>> 11dd03dc7716c29b917e05720576b5341cd0b0ce
    required this.factoryName,
    required this.description,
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

  // ✅ بيتحول من JSON الجاي من الـ Backend
  factory FactoryListingModel.fromJson(Map<String, dynamic> json) {
    // جيب أول صورة من الـ media array لو موجودة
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
      userId: json['userId']?.toString() ?? '', // ← أضيف ده
      factoryName: json['factoryName'] ?? '',
      logo: json['logo'] as String? ?? '', // ✅ يقرأ حقل الـ logo من الـ JSON
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      productCategories: json['productCategories'] ?? '',
      imageUrl: imageUrl,
      rating: (json['rating'] ?? 0.0).toDouble(),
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
