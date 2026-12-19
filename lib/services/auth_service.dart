import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

/// Register, login and logout.
/// Accounts are saved on the phone with shared_preferences.
class AuthService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';

  /// Returns an error message, or null when the account was created.
  static Future<String?> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final users = await _readUsers();
    final cleanEmail = email.trim().toLowerCase();
    if (users.containsKey(cleanEmail)) {
      return 'An account already exists for that email';
    }

    final salt = _createSalt();
    final user = AppUser(
      name: name.trim(),
      email: cleanEmail,
      phone: phone.trim(),
      salt: salt,
      passwordHash: hashPassword(password, salt),
    );
    users[cleanEmail] = user.toJson();
    await _writeUsers(users);
    await _saveSession(cleanEmail);
    return null;
  }

  /// Returns the user, or null when the email or password is wrong.
  static Future<AppUser?> login(String email, String password) async {
    final users = await _readUsers();
    final json = users[email.trim().toLowerCase()];
    if (json == null) return null;

    final user = AppUser.fromJson(json);
    if (hashPassword(password, user.salt) != user.passwordHash) return null;
    await _saveSession(user.email);
    return user;
  }

  static Future<AppUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_currentUserKey);
    if (email == null) return null;
    final json = (await _readUsers())[email];
    return json == null ? null : AppUser.fromJson(json);
  }

  static Future<AppUser> updateProfile(
    AppUser user,
    String name,
    String phone,
  ) async {
    final updated = AppUser(
      name: name.trim(),
      email: user.email,
      phone: phone.trim(),
      salt: user.salt,
      passwordHash: user.passwordHash,
    );
    final users = await _readUsers();
    users[user.email] = updated.toJson();
    await _writeUsers(users);
    return updated;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  /// Salted SHA-256, repeated many times so guessing passwords is slow.
  static String hashPassword(String password, String salt) {
    List<int> bytes = utf8.encode('$salt$password');
    for (int i = 0; i < 10000; i++) {
      bytes = sha256.convert(bytes).bytes;
    }
    return base64Encode(bytes);
  }

  static String _createSalt() {
    final random = Random.secure();
    return base64Encode(List.generate(16, (_) => random.nextInt(256)));
  }

  static Future<void> _saveSession(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, email);
  }

  static Future<Map<String, dynamic>> _readUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_usersKey);
    return text == null ? {} : jsonDecode(text);
  }

  static Future<void> _writeUsers(Map<String, dynamic> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }
}
