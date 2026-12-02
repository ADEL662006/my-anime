import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

// NOTE: Storing anime IDs instead of titles because IDs are unique and stable;
// titles can change, repeat across entries, or differ by language.

/// Service managing user-specific anime favourites using SharedPreferences.
class FavouritesService {
  final SharedPreferences prefs;
  final AuthService authService;

  FavouritesService(this.prefs, this.authService);

  /// Key format per user: 'fav_username' (e.g. 'fav_john')
  String? get _userKey {
    final user = authService.currentUser;
    if (user == null || user.isEmpty) return null;
    return 'fav_$user';
  }

  /// Returns the list of favourite anime IDs for the current user.
  List<String> getIds() {
    final key = _userKey;
    if (key == null) return [];
    return prefs.getStringList(key) ?? [];
  }

  /// Returns true if the anime with [id] is favourited.
  bool isFav(String id) {
    return getIds().contains(id);
  }

  /// Toggles the favourite status of anime [id].
  Future<void> toggle(String id) async {
    final key = _userKey;
    if (key == null) return;

    final currentList = getIds();
    if (currentList.contains(id)) {
      currentList.remove(id);
    } else {
      currentList.add(id);
    }

    await prefs.setStringList(key, currentList);
  }

  /// Removes anime [id] from favourites.
  Future<void> remove(String id) async {
    final key = _userKey;
    if (key == null) return;

    final currentList = getIds();
    if (currentList.contains(id)) {
      currentList.remove(id);
      await prefs.setStringList(key, currentList);
    }
  }
}
