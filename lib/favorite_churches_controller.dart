import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'church_favorite.dart';

class FavoriteChurchesController extends ChangeNotifier {
  FavoriteChurchesController(this._preferences)
    : _favorites = _read(_preferences);

  static const String _storageKey = 'favorite_churches_v1';

  final SharedPreferences _preferences;
  List<ChurchFavorite> _favorites;

  List<ChurchFavorite> get favorites => List.unmodifiable(_favorites);

  bool isSaved(ChurchFavorite favorite) => isUrlSaved(favorite.url);

  bool isUrlSaved(String url) =>
      _favorites.any((favorite) => favorite.url == url);

  Future<bool> toggle(ChurchFavorite favorite) async {
    if (isSaved(favorite)) {
      await remove(favorite.url);
      return false;
    }
    await add(favorite);
    return true;
  }

  Future<void> add(ChurchFavorite favorite) async {
    if (isSaved(favorite)) {
      return;
    }
    _favorites = [..._favorites, favorite];
    await _save();
  }

  Future<void> remove(String url) async {
    final updated = _favorites
        .where((favorite) => favorite.url != url)
        .toList();
    if (updated.length == _favorites.length) {
      return;
    }
    _favorites = updated;
    await _save();
  }

  Future<void> _save() async {
    final encoded = jsonEncode(
      _favorites.map((favorite) => favorite.toJson()).toList(),
    );
    await _preferences.setString(_storageKey, encoded);
    notifyListeners();
  }

  static List<ChurchFavorite> _read(SharedPreferences preferences) {
    final raw = preferences.getString(_storageKey);
    if (raw == null) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return [];
      }
      final favorites = <ChurchFavorite>[];
      for (final item in decoded) {
        if (item is! Map) {
          continue;
        }
        try {
          favorites.add(
            ChurchFavorite.fromJson(Map<String, dynamic>.from(item)),
          );
        } on FormatException {
          continue;
        } on TypeError {
          continue;
        }
      }
      return favorites;
    } on FormatException {
      return [];
    }
  }
}
