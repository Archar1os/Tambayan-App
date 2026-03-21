// lib/models/user_model.dart
class UserModel {
  final String id;
  String displayName;
  String? email;
  String? password;
  bool isGuest;
  bool isAdmin;
  String avatarColor;
  String? avatarImagePath; // local file path from image_picker
  final DateTime createdAt;
  DateTime lastSeen;

  UserModel({
    required this.id,
    required this.displayName,
    this.email,
    this.password,
    this.isGuest = true,
    this.isAdmin = false,
    this.avatarColor = '#2563EB',
    this.avatarImagePath,
    required this.createdAt,
    required this.lastSeen,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      displayName: map['displayName'] as String,
      email: map['email'] as String?,
      password: map['password'] as String?,
      isGuest: (map['isGuest'] as int) == 1,
      isAdmin: (map['isAdmin'] as int) == 1,
      avatarColor: map['avatarColor'] as String? ?? '#2563EB',
      avatarImagePath: map['avatarImagePath'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      lastSeen: DateTime.parse(map['lastSeen'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'displayName': displayName,
      'email': email,
      'password': password,
      'isGuest': isGuest ? 1 : 0,
      'isAdmin': isAdmin ? 1 : 0,
      'avatarColor': avatarColor,
      'avatarImagePath': avatarImagePath,
      'createdAt': createdAt.toIso8601String(),
      'lastSeen': lastSeen.toIso8601String(),
    };
  }

  String get initials {
    final parts = displayName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return '?';
  }

  UserModel copyWith({
    String? displayName,
    String? email,
    String? password,
    bool? isGuest,
    bool? isAdmin,
    String? avatarColor,
    String? avatarImagePath,
    bool clearAvatarImage = false,
  }) {
    return UserModel(
      id: id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      password: password ?? this.password,
      isGuest: isGuest ?? this.isGuest,
      isAdmin: isAdmin ?? this.isAdmin,
      avatarColor: avatarColor ?? this.avatarColor,
      avatarImagePath: clearAvatarImage ? null : (avatarImagePath ?? this.avatarImagePath),
      createdAt: createdAt,
      lastSeen: DateTime.now(),
    );
  }
}
