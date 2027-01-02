import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared Pawket user profile accessible across Luna, Mochi, and future apps.
class PawketProfileStore extends ChangeNotifier {
  PawketProfileStore([this._prefs]);

  static const _userNameKey = 'pawket_shared_user_name_v1';

  SharedPreferences? _prefs;
  bool _loaded = false;
  String _userName = 'Friend';

  bool get isLoaded => _loaded;
  String get userName => _userName;

  Future<void> load({String? fallbackName}) async {
    _prefs ??= await SharedPreferences.getInstance();
    final saved = _prefs!.getString(_userNameKey);
    if (saved != null && saved.trim().isNotEmpty) {
      _userName = saved.trim();
    } else if (fallbackName != null && fallbackName.trim().isNotEmpty) {
      _userName = fallbackName.trim();
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    final trimmed = name.trim();
    _userName = trimmed.isEmpty ? 'Friend' : trimmed;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_userNameKey, _userName);
    notifyListeners();
  }
}
