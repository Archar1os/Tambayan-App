// lib/services/database_service.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';
import '../models/spot_model.dart';
import '../models/review_model.dart';
import '../models/bookmark_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'tambayan.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        displayName TEXT NOT NULL,
        email TEXT,
        password TEXT,
        isGuest INTEGER NOT NULL DEFAULT 1,
        isAdmin INTEGER NOT NULL DEFAULT 0,
        avatarColor TEXT DEFAULT '#2563EB',
        avatarImagePath TEXT,
        createdAt TEXT NOT NULL,
        lastSeen TEXT NOT NULL
      )
    ''');

    // Study spots table
    await db.execute('''
      CREATE TABLE spots (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        address TEXT NOT NULL,
        category TEXT NOT NULL,
        wifi INTEGER DEFAULT 0,
        wifiSpeed TEXT,
        powerOutlets INTEGER DEFAULT 0,
        noiseLevel TEXT DEFAULT 'moderate',
        openHours TEXT,
        priceRange TEXT DEFAULT 'free',
        imageUrls TEXT DEFAULT '[]',
        localImagePaths TEXT DEFAULT '[]',
        tags TEXT DEFAULT '[]',
        avgRating REAL DEFAULT 0.0,
        reviewCount INTEGER DEFAULT 0,
        latitude REAL,
        longitude REAL,
        addedBy TEXT,
        isApproved INTEGER DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');

    // Reviews table
    await db.execute('''
      CREATE TABLE reviews (
        id TEXT PRIMARY KEY,
        spotId TEXT NOT NULL,
        userId TEXT NOT NULL,
        userName TEXT NOT NULL,
        rating REAL NOT NULL,
        comment TEXT,
        wifiRating REAL DEFAULT 0,
        noiseRating REAL DEFAULT 0,
        powerRating REAL DEFAULT 0,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (spotId) REFERENCES spots(id),
        FOREIGN KEY (userId) REFERENCES users(id)
      )
    ''');

    // Bookmarks table
    await db.execute('''
      CREATE TABLE bookmarks (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        spotId TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES users(id),
        FOREIGN KEY (spotId) REFERENCES spots(id)
      )
    ''');

    // Seed admin account
    await db.insert('users', {
      'id': 'admin-001',
      'displayName': 'Admin',
      'email': 'admin@tambayan.app',
      'password': 'Admin@2024!',
      'isGuest': 0,
      'isAdmin': 1,
      'avatarColor': '#EF4444',
      'createdAt': DateTime.now().toIso8601String(),
      'lastSeen': DateTime.now().toIso8601String(),
    });

    // Seed sample spots
    await _seedSpots(db);
  }

  Future<void> _seedSpots(Database db) async {
    final spots = [
      {
        'id': 'spot-001',
        'name': 'HubSpot Cafe',
        'description': 'A modern study cafe with premium coffee, fast WiFi, and plenty of power outlets. Great ambiance for focused work. Located right at the front of BartMall — easy to find from HAU!',
        'address': 'Near Gate 3, Front of BartMall, Angeles City, Pampanga',
        'category': 'café',
        'wifi': 1,
        'wifiSpeed': 'fast',
        'powerOutlets': 1,
        'noiseLevel': 'moderate',
        'openHours': '7:00 AM - 10:00 PM',
        'priceRange': 'budget',
        'imageUrls': '["https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800","https://images.unsplash.com/photo-1521017432531-fbd92d768814?w=800"]',
        'tags': '["wifi","power","coffee","ac","budget"]',
        'avgRating': 4.7,
        'reviewCount': 89,
        'latitude': 15.1450,
        'longitude': 120.5960,
        'addedBy': 'admin-001',
        'isApproved': 1,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'spot-002',
        'name': 'Los Komunidad',
        'description': 'A community cafe where coffee, music, and connection come together. Enjoy our signature Komunidad Coffee with house jazz. Great for individual study and small group hangouts.',
        'address': 'Angeles City, Pampanga',
        'category': 'café',
        'wifi': 1,
        'wifiSpeed': 'medium',
        'powerOutlets': 1,
        'noiseLevel': 'quiet',
        'openHours': '7:00 AM - 9:00 PM',
        'priceRange': 'budget',
        'imageUrls': '["https://images.unsplash.com/photo-1445116572660-236099ec97a0?w=800","https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=800"]',
        'tags': '["wifi","power","budget","air-conditioned","individual","group"]',
        'avgRating': 4.8,
        'reviewCount': 156,
        'latitude': 15.1465,
        'longitude': 120.5890,
        'addedBy': 'admin-001',
        'isApproved': 1,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'spot-003',
        'name': 'TNC Computer Shop',
        'description': 'Reliable computer shop near HAU. Affordable rates for printing, PC use, and school projects. Budget-friendly and practical for HAU students.',
        'address': 'Angeles City, Pampanga',
        'category': 'coworking',
        'wifi': 1,
        'wifiSpeed': 'medium',
        'powerOutlets': 1,
        'noiseLevel': 'moderate',
        'openHours': '8:00 AM - 9:00 PM',
        'priceRange': 'budget',
        'imageUrls': '["https://images.unsplash.com/photo-1497366216548-37526070297c?w=800","https://images.unsplash.com/photo-1497366754035-f200968a6e72?w=800"]',
        'tags': '["wifi","power","budget","printing","computers"]',
        'avgRating': 4.6,
        'reviewCount': 44,
        'latitude': 15.1480,
        'longitude': 120.5920,
        'addedBy': 'admin-001',
        'isApproved': 1,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'spot-004',
        'name': 'HAU Library - 2nd Floor',
        'description': 'The Holy Angel University Library 2nd floor is the go-to silent study zone on campus. Free for HAU students, air-conditioned, and stocked with references. Bring your student ID.',
        'address': 'Holy Angel University, Angeles City, Pampanga',
        'category': 'library',
        'wifi': 1,
        'wifiSpeed': 'medium',
        'powerOutlets': 1,
        'noiseLevel': 'silent',
        'openHours': '8:00 AM - 7:00 PM (Mon-Sat)',
        'priceRange': 'free',
        'imageUrls': '["https://images.unsplash.com/photo-1568667256549-094345857637?w=800","https://images.unsplash.com/photo-1481627834876-b7833e8f5570?w=800"]',
        'tags': '["free","silent","wifi","ac","library","hau"]',
        'avgRating': 4.5,
        'reviewCount': 203,
        'latitude': 15.1472,
        'longitude': 120.5945,
        'addedBy': 'admin-001',
        'isApproved': 1,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'spot-005',
        'name': 'BartMall Food Court',
        'description': 'The BartMall food court right across HAU Gate 3. Affordable food and decent seating. Gets busy at lunch but quiets down after 2PM. Good WiFi near the center tables.',
        'address': 'BartMall, Front of HAU Gate 3, Angeles City, Pampanga',
        'category': 'diner',
        'wifi': 1,
        'wifiSpeed': 'slow',
        'powerOutlets': 0,
        'noiseLevel': 'lively',
        'openHours': '10:00 AM - 9:00 PM',
        'priceRange': 'budget',
        'imageUrls': '["https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800","https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800"]',
        'tags': '["food","budget","wifi","near-hau","group"]',
        'avgRating': 4.0,
        'reviewCount': 67,
        'latitude': 15.1455,
        'longitude': 120.5955,
        'addedBy': 'admin-001',
        'isApproved': 1,
        'createdAt': DateTime.now().toIso8601String(),
      },
    ];

    for (final spot in spots) {
      await db.insert('spots', spot);
    }

    // Seed reviews
    final reviews = [
      {
        'id': 'rev-001',
        'spotId': 'spot-001',
        'userId': 'admin-001',
        'userName': 'Admin',
        'rating': 5.0,
        'comment': 'One of my favorite spots! The atmosphere is perfect for studying.',
        'wifiRating': 4.5,
        'noiseRating': 5.0,
        'powerRating': 4.0,
        'createdAt': DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
      },
      {
        'id': 'rev-002',
        'spotId': 'spot-002',
        'userId': 'admin-001',
        'userName': 'Admin',
        'rating': 4.5,
        'comment': 'Great silent section. Just bring your own snacks though!',
        'wifiRating': 4.0,
        'noiseRating': 5.0,
        'powerRating': 5.0,
        'createdAt': DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
      },
    ];

    for (final review in reviews) {
      await db.insert('reviews', review);
    }
  }

  // ── USER OPERATIONS ──────────────────────────────────────────────

  Future<UserModel?> getUserById(String id) async {
    final db = await database;
    final result = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final result = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<UserModel?> signIn(String email, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ? AND isGuest = 0',
      whereArgs: [email, password],
    );
    if (result.isEmpty) return null;
    await db.update('users', {'lastSeen': DateTime.now().toIso8601String()},
        where: 'id = ?', whereArgs: [result.first['id']]);
    return UserModel.fromMap(result.first);
  }

  Future<bool> emailExists(String email) async {
    final db = await database;
    final result = await db.query('users', where: 'email = ?', whereArgs: [email]);
    return result.isNotEmpty;
  }

  Future<UserModel> createUser(UserModel user) async {
    final db = await database;
    await db.insert('users', user.toMap());
    return user;
  }

  Future<void> updateUser(UserModel user) async {
    final db = await database;
    await db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  Future<List<UserModel>> getAllUsers() async {
    final db = await database;
    final result = await db.query('users', orderBy: 'createdAt DESC');
    return result.map((e) => UserModel.fromMap(e)).toList();
  }

  Future<void> deleteUser(String id) async {
    final db = await database;
    await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  // ── SPOT OPERATIONS ──────────────────────────────────────────────

  Future<List<SpotModel>> getApprovedSpots({String? category, String? search}) async {
    final db = await database;
    String where = 'isApproved = 1';
    List<dynamic> whereArgs = [];

    if (category != null && category != 'all') {
      where += ' AND category = ?';
      whereArgs.add(category);
    }
    if (search != null && search.isNotEmpty) {
      where += ' AND (name LIKE ? OR description LIKE ? OR address LIKE ?)';
      whereArgs.addAll(['%$search%', '%$search%', '%$search%']);
    }

    final result = await db.query('spots',
        where: where, whereArgs: whereArgs, orderBy: 'avgRating DESC');
    return result.map((e) => SpotModel.fromMap(e)).toList();
  }

  Future<List<SpotModel>> getPendingSpots() async {
    final db = await database;
    final result = await db.query('spots', where: 'isApproved = 0', orderBy: 'createdAt DESC');
    return result.map((e) => SpotModel.fromMap(e)).toList();
  }

  Future<SpotModel?> getSpotById(String id) async {
    final db = await database;
    final result = await db.query('spots', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return SpotModel.fromMap(result.first);
  }

  Future<SpotModel> createSpot(SpotModel spot) async {
    final db = await database;
    await db.insert('spots', spot.toMap());
    return spot;
  }

  Future<void> updateSpot(SpotModel spot) async {
    final db = await database;
    await db.update('spots', spot.toMap(), where: 'id = ?', whereArgs: [spot.id]);
  }

  Future<void> approveSpot(String spotId) async {
    final db = await database;
    await db.update('spots', {'isApproved': 1}, where: 'id = ?', whereArgs: [spotId]);
  }

  Future<void> deleteSpot(String id) async {
    final db = await database;
    await db.delete('spots', where: 'id = ?', whereArgs: [id]);
    await db.delete('reviews', where: 'spotId = ?', whereArgs: [id]);
    await db.delete('bookmarks', where: 'spotId = ?', whereArgs: [id]);
  }

  Future<void> updateSpotRating(String spotId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT AVG(rating) as avg, COUNT(*) as cnt FROM reviews WHERE spotId = ?',
      [spotId],
    );
    final avg = (result.first['avg'] as num?)?.toDouble() ?? 0.0;
    final cnt = result.first['cnt'] as int? ?? 0;
    await db.update('spots', {'avgRating': avg, 'reviewCount': cnt},
        where: 'id = ?', whereArgs: [spotId]);
  }

  // ── REVIEW OPERATIONS ──────────────────────────────────────────────

  Future<List<ReviewModel>> getReviewsForSpot(String spotId) async {
    final db = await database;
    final result = await db.query('reviews',
        where: 'spotId = ?', whereArgs: [spotId], orderBy: 'createdAt DESC');
    return result.map((e) => ReviewModel.fromMap(e)).toList();
  }

  Future<bool> hasUserReviewed(String userId, String spotId) async {
    final db = await database;
    final result = await db.query('reviews',
        where: 'userId = ? AND spotId = ?', whereArgs: [userId, spotId]);
    return result.isNotEmpty;
  }

  Future<ReviewModel> createReview(ReviewModel review) async {
    final db = await database;
    await db.insert('reviews', review.toMap());
    await updateSpotRating(review.spotId);
    return review;
  }

  Future<void> deleteReview(String id, String spotId) async {
    final db = await database;
    await db.delete('reviews', where: 'id = ?', whereArgs: [id]);
    await updateSpotRating(spotId);
  }

  // ── BOOKMARK OPERATIONS ──────────────────────────────────────────────

  Future<List<SpotModel>> getBookmarkedSpots(String userId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT s.* FROM spots s
      INNER JOIN bookmarks b ON s.id = b.spotId
      WHERE b.userId = ? AND s.isApproved = 1
      ORDER BY b.createdAt DESC
    ''', [userId]);
    return result.map((e) => SpotModel.fromMap(e)).toList();
  }

  Future<bool> isBookmarked(String userId, String spotId) async {
    final db = await database;
    final result = await db.query('bookmarks',
        where: 'userId = ? AND spotId = ?', whereArgs: [userId, spotId]);
    return result.isNotEmpty;
  }

  Future<void> toggleBookmark(String userId, String spotId) async {
    final db = await database;
    final exists = await isBookmarked(userId, spotId);
    if (exists) {
      await db.delete('bookmarks',
          where: 'userId = ? AND spotId = ?', whereArgs: [userId, spotId]);
    } else {
      await db.insert('bookmarks', {
        'id': '${userId}_${spotId}_${DateTime.now().millisecondsSinceEpoch}',
        'userId': userId,
        'spotId': spotId,
        'createdAt': DateTime.now().toIso8601String(),
      });
    }
  }

  // ── STATS ──────────────────────────────────────────────

  Future<Map<String, int>> getAdminStats() async {
    final db = await database;
    final spots = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM spots WHERE isApproved = 1')) ??
        0;
    final pending = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM spots WHERE isApproved = 0')) ??
        0;
    final users = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM users WHERE isAdmin = 0')) ??
        0;
    final reviews =
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM reviews')) ?? 0;
    return {'spots': spots, 'pending': pending, 'users': users, 'reviews': reviews};
  }
}
