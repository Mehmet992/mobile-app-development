import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';

/// Favori ürün ID'lerini ve tema tercihini cihazda kalıcı olarak saklar.
/// Sepet verisi stok tutarlılığı nedeniyle yalnızca oturum içinde tutulur.
class LocalStorageService {
  static const String _favoritesKey = 'mini_katalog_favorite_ids';
  static const String _darkModeKey = 'mini_katalog_dark_mode';

  Future<Set<int>> getFavoriteIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = prefs.getStringList(_favoritesKey) ?? const [];
      return rawList.map(int.tryParse).whereType<int>().toSet();
    } catch (e) {
      log('Favoriler okunurken hata oluştu: $e');
      return <int>{};
    }
  }

  Future<void> saveFavoriteIds(Set<int> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _favoritesKey,
        ids.map((id) => id.toString()).toList(),
      );
    } catch (e) {
      log('Favoriler kaydedilirken hata oluştu: $e');
    }
  }

  Future<bool> getDarkMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_darkModeKey) ?? false;
    } catch (e) {
      log('Tema tercihi okunurken hata oluştu: $e');
      return false;
    }
  }

  Future<void> saveDarkMode(bool isDarkMode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_darkModeKey, isDarkMode);
    } catch (e) {
      log('Tema tercihi kaydedilirken hata oluştu: $e');
    }
  }
}
