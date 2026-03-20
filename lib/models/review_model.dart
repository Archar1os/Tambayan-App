// lib/models/review_model.dart
class ReviewModel {
  final String id;
  final String spotId;
  final String userId;
  final String userName;
  final double rating;
  final String? comment;
  final double wifiRating;
  final double noiseRating;
  final double powerRating;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.spotId,
    required this.userId,
    required this.userName,
    required this.rating,
    this.comment,
    this.wifiRating = 0,
    this.noiseRating = 0,
    this.powerRating = 0,
    required this.createdAt,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: map['id'] as String,
      spotId: map['spotId'] as String,
      userId: map['userId'] as String,
      userName: map['userName'] as String,
      rating: (map['rating'] as num).toDouble(),
      comment: map['comment'] as String?,
      wifiRating: (map['wifiRating'] as num?)?.toDouble() ?? 0,
      noiseRating: (map['noiseRating'] as num?)?.toDouble() ?? 0,
      powerRating: (map['powerRating'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'spotId': spotId,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'wifiRating': wifiRating,
      'noiseRating': noiseRating,
      'powerRating': powerRating,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inDays > 30) return '${(diff.inDays / 30).floor()}mo ago';
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}min ago';
    return 'Just now';
  }
}

// lib/models/bookmark_model.dart
class BookmarkModel {
  final String id;
  final String userId;
  final String spotId;
  final DateTime createdAt;

  BookmarkModel({
    required this.id,
    required this.userId,
    required this.spotId,
    required this.createdAt,
  });

  factory BookmarkModel.fromMap(Map<String, dynamic> map) {
    return BookmarkModel(
      id: map['id'] as String,
      userId: map['userId'] as String,
      spotId: map['spotId'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'spotId': spotId,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
