// lib/services/auth_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import 'database_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final _db = DatabaseService();
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isGuest => _currentUser?.isGuest ?? true;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  static const _userIdKey = 'current_user_id';

  static const List<String> _adjectives = [
    'Sleepy', 'Caffeinated', 'Focused', 'Chill', 'Studious',
    'Bookish', 'Nerdy', 'Tired', 'Ambitious', 'Curious',
    'Wandering', 'Hustling', 'Grinding', 'Cozy', 'Witty',
  ];
  static const List<String> _nouns = [
    'Panda', 'Koala', 'Scholar', 'Nerd', 'Bookworm',
    'Owl', 'Fox', 'Bean', 'Potato', 'Mochi',
    'Latte', 'Crammer', 'Sleeper', 'Grinder', 'Llama',
  ];

  static const List<String> _avatarColors = [
    '#2563EB', '#7C3AED', '#DB2777', '#059669',
    '#D97706', '#DC2626', '#0284C7', '#9333EA',
  ];

  String _generateGuestName() {
    final adj = _adjectives[DateTime.now().millisecond % _adjectives.length];
    final noun = _nouns[DateTime.now().microsecond % _nouns.length];
    return '$adj $noun';
  }

  String _randomColor() {
    return _avatarColors[DateTime.now().millisecondsSinceEpoch % _avatarColors.length];
  }

  Future<UserModel> initSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getString(_userIdKey);
    if (savedId != null) {
      final user = await _db.getUserById(savedId);
      if (user != null) {
        _currentUser = user;
        return user;
      }
    }
    return createGuestSession();
  }

  Future<UserModel> createGuestSession() async {
    final id = const Uuid().v4();
    final guest = UserModel(
      id: id,
      displayName: _generateGuestName(),
      isGuest: true,
      isAdmin: false,
      avatarColor: _randomColor(),
      createdAt: DateTime.now(),
      lastSeen: DateTime.now(),
    );
    await _db.createUser(guest);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, id);
    _currentUser = guest;
    return guest;
  }

  Future<UserModel?> signIn(String email, String password) async {
    final user = await _db.signIn(email.trim().toLowerCase(), password);
    if (user != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userIdKey, user.id);
      _currentUser = user;
    }
    return user;
  }

  Future<({bool success, String? error})> signUp({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (await _db.emailExists(normalizedEmail)) {
      return (success: false, error: 'Email already in use');
    }
    final id = const Uuid().v4();
    final user = UserModel(
      id: id,
      displayName: displayName.trim(),
      email: normalizedEmail,
      password: password,
      isGuest: false,
      isAdmin: false,
      avatarColor: _randomColor(),
      createdAt: DateTime.now(),
      lastSeen: DateTime.now(),
    );
    await _db.createUser(user);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, id);
    _currentUser = user;
    return (success: true, error: null);
  }

  Future<({bool success, String? error})> linkGuestAccount({
    required String displayName,
    required String email,
    required String password,
  }) async {
    if (_currentUser == null) return (success: false, error: 'No session');
    final normalizedEmail = email.trim().toLowerCase();
    if (await _db.emailExists(normalizedEmail)) {
      return (success: false, error: 'Email already in use');
    }
    final updated = _currentUser!.copyWith(
      displayName: displayName.trim(),
      email: normalizedEmail,
      password: password,
      isGuest: false,
    );
    await _db.updateUser(updated);
    _currentUser = updated;
    return (success: true, error: null);
  }

  Future<void> updateProfile({
    String? displayName,
    String? avatarColor,
    String? avatarImagePath,
    bool clearAvatarImage = false,
  }) async {
    if (_currentUser == null) return;
    final updated = _currentUser!.copyWith(
      displayName: displayName,
      avatarColor: avatarColor,
      avatarImagePath: avatarImagePath,
      clearAvatarImage: clearAvatarImage,
    );
    await _db.updateUser(updated);
    _currentUser = updated;
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    _currentUser = null;
  }

  Future<void> clearAndRestart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    _currentUser = null;
  }
}
