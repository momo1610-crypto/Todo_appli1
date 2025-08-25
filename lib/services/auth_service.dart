import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';

class AuthService {
  static const String _authTokenKey = 'auth_token';

  static Future<bool> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(Constants.sharedPrefsUserKey);
    if (userJson == null) return false;

    final Map<String, dynamic> userMap = jsonDecode(userJson);
    final user = User.fromJson(userMap);

    final hashedInputPassword = hashPassword(password);
    if (user.email.toLowerCase() == email.toLowerCase() &&
        user.passwordHash == hashedInputPassword) {
      await prefs.setInt(_authTokenKey, user.id);
      return true;
    }
    return false;
  }

  static Future<bool> register(String username, String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(Constants.sharedPrefsUserKey);
    if (userJson != null) {
      final existingUser = User.fromJson(jsonDecode(userJson));
      if (existingUser.email.toLowerCase() == email.toLowerCase()) {
        return false;
      }
    }

    final hashedPassword = hashPassword(password);
    final newUser = User(
      id: DateTime.now().millisecondsSinceEpoch, // génère un int unique
      username: username,
      email: email,
      passwordHash: hashedPassword,
      profileImageUrl: 'https://i.pravatar.cc/150?u=$email',
    );

    await prefs.setString(Constants.sharedPrefsUserKey, jsonEncode(newUser.toJson()));
    await prefs.setInt(_authTokenKey, newUser.id);
    return true;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_authTokenKey);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getInt(_authTokenKey);
    if (token == null) return false;

    final userJson = prefs.getString(Constants.sharedPrefsUserKey);
    if (userJson == null) {
      await prefs.remove(_authTokenKey);
      return false;
    }
    return true;
  }

  static Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(Constants.sharedPrefsUserKey);
    if (userJson == null) return null;
    return User.fromJson(jsonDecode(userJson));
  }
}
