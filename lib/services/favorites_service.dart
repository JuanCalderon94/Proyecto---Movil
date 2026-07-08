import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  static const _key = 'favorite_products';

  Future<Set<int>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_key);
    if (jsonStr == null) {
      return <int>{};
    }
    try {
      final List<dynamic> decoded = jsonDecode(jsonStr);
      return decoded.map((e) => (e as int)).toSet();
    } catch (_) {
      return <int>{};
    }
  }

  Future<void> toggleFavorite(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final favs = await getFavorites();
    if (favs.contains(productId)) {
      favs.remove(productId);
    } else {
      favs.add(productId);
    }
    await prefs.setString(_key, jsonEncode(favs.toList()));
  }

  Future<bool> isFavorite(int productId) async {
    final favs = await getFavorites();
    return favs.contains(productId);
  }
}
