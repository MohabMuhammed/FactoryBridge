class ReviewModel {
  final String id;
  final String userId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  static String _parseUserId(Map<String, dynamic> json) {
    if (json['userId'] != null) return json['userId'].toString();
    if (json['user'] != null) {
      final userValue = json['user'];
      if (userValue is Map<String, dynamic>) {
        return userValue['_id']?.toString() ??
            userValue['id']?.toString() ??
            '';
      }
      return userValue.toString();
    }
    return '';
  }

  // Convert data from JSON to the model
  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      userId: _parseUserId(json),
      userName:
          json['userName']?.toString() ??
          json['username']?.toString() ??
          'Anonymous',
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment']?.toString() ?? '',
      createdAt: DateTime.parse(
        json['createdAt']?.toString() ?? DateTime.now().toIso8601String(),
      ),
    );
  }
}
