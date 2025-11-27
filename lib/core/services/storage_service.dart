// lib/services/storage_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/storage_keys.dart';
import '../models/user.dart';

class StorageService {
  late SharedPreferences _prefs;

  // Initialize storage
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Save token
  Future<void> saveToken(String token) async {
    await _prefs.setString(StorageKeys.token, token);
  }

  // Get token
  Future<String?> getToken() async {
    return _prefs.getString(StorageKeys.token);
  }

  // Save user info
  Future<void> saveUserInfo(User user) async {
    await _prefs.setInt(StorageKeys.userId, user.id);
    await _prefs.setString(StorageKeys.userEmail, user.email);
    await _prefs.setString(StorageKeys.username, user.username);
  }

  // Get user info
  Future<User?> getUserInfo() async {
    final userId = _prefs.getInt(StorageKeys.userId);
    final email = _prefs.getString(StorageKeys.userEmail);
    final username = _prefs.getString(StorageKeys.username);

    if (userId == null || email == null || username == null) {
      return null;
    }

    return User(
      id: userId,
      email: email,
      username: username,
      createdAt: DateTime.now(), // Placeholder
      updatedAt: DateTime.now(), // Placeholder
    );
  }

  // Clear all data
  Future<void> clearAll() async {
    await _prefs.clear();
  }

  // Remove specific key
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }
}
