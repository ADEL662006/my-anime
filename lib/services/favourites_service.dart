import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavouritesService {
  final SharedPreferences prefs;
  final AuthService authService;

  FavouritesService(this.prefs, this.authService);

  String? get _userKey {
    final user = authService.currentUser;
    if (user == null || user.isEmpty) return null;
    return 'fav_$user';
  }

  List<String> getIds() {
    final key = _userKey;
    if (key == null) return [];
    return prefs.getStringList(key) ?? [];
  }

  bool isFav(String id) {
    return getIds().contains(id);
  }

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
