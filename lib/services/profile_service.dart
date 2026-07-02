import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

class ProfileService {
  // Mỗi user có key profile riêng biệt: "profile_<username>"
  // để nhiều tài khoản trên cùng thiết bị không ghi đè lẫn nhau
  String _key(String username) => 'profile_$username';

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(profile.username), jsonEncode(profile.toJson()));
  }

  Future<UserProfile> loadProfile(String username) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(username));
    if (raw == null) {
      return UserProfile(username: username, displayName: username);
    }
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
