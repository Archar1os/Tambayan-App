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
