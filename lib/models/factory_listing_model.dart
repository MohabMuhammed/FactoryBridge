class FactoryListingModel {
  final String id;
  final String factoryName;
  final String description;
  final String imageUrl;
  final double rating;
  final bool isBestSeller;
  bool isFavorite;

  FactoryListingModel({
    required this.id,
    required this.factoryName,
    required this.description,
    required this.imageUrl,
    required this.rating,
    this.isBestSeller = false,
    this.isFavorite = false,
  });

  factory FactoryListingModel.fromJson(Map<String, dynamic> json) {
    return FactoryListingModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      factoryName:
          json['name'] as String? ??
          json['factoryName'] as String? ??
          'FactoryName',
      description:
          json['description'] as String? ?? 'Description not available',
      imageUrl:
          json['imageUrl'] as String? ?? json['image_url'] as String? ?? '',
      rating: (json['rating'] is num
          ? (json['rating'] as num).toDouble()
          : 0.0),
      isBestSeller: json['isBestSeller'] as bool? ?? false,
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'factoryName': factoryName,
      'name': factoryName,
      'description': description,
      'imageUrl': imageUrl,
      'rating': rating,
      'isBestSeller': isBestSeller,
      'isFavorite': isFavorite,
    };
  }
}
