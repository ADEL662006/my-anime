import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AuthService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'currentUser';

  final SharedPreferences prefs;

  AuthService(this.prefs);

  String? get currentUser => prefs.getString(_currentUserKey);

  Map<String, String> _getUsersMap() {
    final rawJson = prefs.getString(_usersKey);
    if (rawJson == null || rawJson.isEmpty) {
      return {};
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is Map) {
        return decoded.map(
          (key, value) => MapEntry(key.toString(), value.toString()),
        );
      }
    } catch (_) {}
    return {};
  }

  Future<void> login(String username, String password) async {
    final cleanUsername = username.trim();
    final users = _getUsersMap();

    if (!users.containsKey(cleanUsername) ||
        users[cleanUsername] != password) {
      throw Exception('Wrong username or password');
    }

    await prefs.setString(_currentUserKey, cleanUsername);
  }

  Future<void> signUp(String username, String password) async {
    final cleanUsername = username.trim();
    final users = _getUsersMap();

    if (users.containsKey(cleanUsername)) {
      throw Exception('Username already exists');
    }

    users[cleanUsername] = password;
    await prefs.setString(_usersKey, jsonEncode(users));
    await prefs.setString(_currentUserKey, cleanUsername);
  }

  Future<void> logout() async {
    await prefs.remove(_currentUserKey);
  }
}
