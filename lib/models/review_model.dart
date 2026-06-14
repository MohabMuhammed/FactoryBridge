class ReviewModel {
  final String id;
  final String userId;
  final String userName;
  final String? userImageUrl;
  final double rating;
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.userImageUrl,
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
      userName: _parseUserName(json),
      userImageUrl: _parseUserImageUrl(json),
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment']?.toString() ?? '',
      createdAt: DateTime.parse(
        json['createdAt']?.toString() ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  static String _parseUserName(Map<String, dynamic> json) {
    if (json['userName'] != null) return json['userName'].toString();
    if (json['username'] != null) return json['username'].toString();
    if (json['brandName'] != null) return json['brandName'].toString();
    if (json['name'] != null) return json['name'].toString();
    if (json['user'] != null) {
      final userValue = json['user'];
      if (userValue is Map<String, dynamic>) {
        return userValue['username']?.toString() ??
            userValue['name']?.toString() ??
            userValue['brandName']?.toString() ??
            userValue['_id']?.toString() ??
            userValue['id']?.toString() ??
            'Anonymous';
      }
      return userValue.toString();
    }
    return 'Anonymous';
  }

  static String? _parseUserImageUrl(Map<String, dynamic> json) {
    final candidates = <String?>[
      json['brandLogo']?.toString(),
      json['logo']?.toString(),
      json['imageUrl']?.toString(),
      json['avatar']?.toString(),
      json['profileImageUrl']?.toString(),
    ];

    if (json['user'] is Map<String, dynamic>) {
      final userJson = json['user'] as Map<String, dynamic>;
      candidates.addAll([
        userJson['brandLogo']?.toString(),
        userJson['logo']?.toString(),
        userJson['imageUrl']?.toString(),
        userJson['avatar']?.toString(),
        userJson['profileImageUrl']?.toString(),
      ]);
    }

    return candidates.firstWhere(
      (url) => url != null && url.isNotEmpty,
      orElse: () => null,
    );
  }
}
