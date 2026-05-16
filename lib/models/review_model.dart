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

  // تحويل البيانات من JSON لـ Model
  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['_id'],
      userName: json['userName'],
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment']?.toString() ?? '',
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
