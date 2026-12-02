import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// NOTE: Saving passwords in SharedPreferences is NOT safe!
// Done only for practice; real auth with JWT + secure storage comes later.

/// Authentication service managing user accounts and session persistence.
class AuthService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'currentUser';

  final SharedPreferences prefs;

  AuthService(this.prefs);

  /// Returns the currently logged-in username, or null if no active session.
  String? get currentUser => prefs.getString(_currentUserKey);

  /// Returns the stored map of usernames to passwords.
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

  /// Attempts to log in with [username] and [password].
  Future<void> login(String username, String password) async {
    final cleanUsername = username.trim();
    final users = _getUsersMap();

    if (!users.containsKey(cleanUsername) ||
        users[cleanUsername] != password) {
      throw Exception('Wrong username or password');
    }

    await prefs.setString(_currentUserKey, cleanUsername);
  }

  /// Attempts to create a new user account with [username] and [password].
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

  /// Clears the active user session.
  Future<void> logout() async {
    await prefs.remove(_currentUserKey);
  }
}
