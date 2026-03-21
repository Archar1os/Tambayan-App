// lib/models/spot_model.dart
import 'dart:convert';

class SpotModel {
  final String id;
  String name;
  String description;
  String address;
  String category;
  bool wifi;
  String? wifiSpeed;
  bool powerOutlets;
  String noiseLevel;
  String? openHours;
  String priceRange;
  List<String> imageUrls;
  List<String> localImagePaths; // locally picked images
  List<String> tags;
  double avgRating;
  int reviewCount;
  double? latitude;
  double? longitude;
  String? addedBy;
  bool isApproved;
  final DateTime createdAt;

  SpotModel({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.category,
    this.wifi = false,
    this.wifiSpeed,
    this.powerOutlets = false,
    this.noiseLevel = 'moderate',
    this.openHours,
    this.priceRange = 'free',
    this.imageUrls = const [],
    this.localImagePaths = const [],
    this.tags = const [],
    this.avgRating = 0.0,
    this.reviewCount = 0,
    this.latitude,
    this.longitude,
    this.addedBy,
    this.isApproved = false,
    required this.createdAt,
  });

  factory SpotModel.fromMap(Map<String, dynamic> map) {
    List<String> parseList(dynamic val) {
      if (val == null) return [];
      try {
        return List<String>.from(jsonDecode(val as String));
      } catch (_) {
        return [];
      }
    }

    return SpotModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      address: map['address'] as String,
      category: map['category'] as String,
      wifi: (map['wifi'] as int?) == 1,
      wifiSpeed: map['wifiSpeed'] as String?,
      powerOutlets: (map['powerOutlets'] as int?) == 1,
      noiseLevel: map['noiseLevel'] as String? ?? 'moderate',
      openHours: map['openHours'] as String?,
      priceRange: map['priceRange'] as String? ?? 'free',
      imageUrls: parseList(map['imageUrls']),
      localImagePaths: parseList(map['localImagePaths']),
      tags: parseList(map['tags']),
      avgRating: (map['avgRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: map['reviewCount'] as int? ?? 0,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      addedBy: map['addedBy'] as String?,
      isApproved: (map['isApproved'] as int?) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'address': address,
      'category': category,
      'wifi': wifi ? 1 : 0,
      'wifiSpeed': wifiSpeed,
      'powerOutlets': powerOutlets ? 1 : 0,
      'noiseLevel': noiseLevel,
      'openHours': openHours,
      'priceRange': priceRange,
      'imageUrls': jsonEncode(imageUrls),
      'localImagePaths': jsonEncode(localImagePaths),
      'tags': jsonEncode(tags),
      'avgRating': avgRating,
      'reviewCount': reviewCount,
      'latitude': latitude,
      'longitude': longitude,
      'addedBy': addedBy,
      'isApproved': isApproved ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Returns the best available thumbnail — local path first, then URL, then placeholder
  String get thumbnail {
    if (localImagePaths.isNotEmpty) return localImagePaths.first;
    if (imageUrls.isNotEmpty) return imageUrls.first;
    return '';
  }

  bool get hasLocalImages => localImagePaths.isNotEmpty;

  /// All displayable images: local paths first, then URLs
  List<String> get allImages {
    final all = [...localImagePaths, ...imageUrls];
    return all.isEmpty ? [] : all;
  }

  String get categoryEmoji {
    switch (category) {
      case 'café': return '☕';
      case 'library': return '📚';
      case 'coworking': return '💼';
      case 'diner': return '🍽️';
      case 'park': return '🌳';
      default: return '📍';
    }
  }

  String get noiseLevelLabel {
    switch (noiseLevel) {
      case 'silent': return 'Silent';
      case 'quiet': return 'Quiet';
      case 'moderate': return 'Moderate';
      case 'lively': return 'Lively';
      default: return 'Moderate';
    }
  }

  String get priceLabel {
    switch (priceRange) {
      case 'free': return 'Free';
      case 'budget': return '₱';
      case 'moderate': return '₱₱';
      case 'premium': return '₱₱₱';
      default: return 'Free';
    }
  }

  String get wifiSpeedLabel {
    switch (wifiSpeed) {
      case 'blazing': return 'Blazing Fast';
      case 'fast': return 'Fast';
      case 'medium': return 'Medium';
      case 'slow': return 'Slow';
      default: return 'N/A';
    }
  }
}
