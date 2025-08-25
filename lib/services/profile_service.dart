import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../utils/constants.dart';

class ProfileService {
  static Future<User?> getProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(Constants.sharedPrefsUserKey);
    if (userJson == null) return null;
    return User.fromJson(jsonDecode(userJson));
  }

  static Future<void> updateProfile(User updatedUser) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(Constants.sharedPrefsUserKey, jsonEncode(updatedUser.toJson()));
  }
}
