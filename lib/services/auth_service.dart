import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Quản lý đăng ký / đăng nhập đơn giản bằng shared_preferences.
///
/// LƯU Ý: đây là cách lưu phù hợp cho mục đích học tập/demo.
/// Trong ứng dụng thực tế không nên lưu mật khẩu dạng plain text
/// xuống local storage; cần hash mật khẩu (vd: bcrypt) hoặc xác thực
/// qua backend/API thật.
class AuthService {
  static const String _usersKey = 'registered_users'; // Map<username, password>
  static const String _currentUserKey = 'current_logged_in_user';

  Future<Map<String, String>> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((key, value) => MapEntry(key, value as String));
  }

  Future<void> _saveUsers(Map<String, String> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  /// Đăng ký tài khoản mới.
  /// Trả về null nếu thành công, hoặc thông báo lỗi nếu thất bại
  /// (ví dụ username đã tồn tại).
  Future<String?> register(String username, String password) async {
    final users = await _loadUsers();
    if (users.containsKey(username)) {
      return 'Tên đăng nhập đã tồn tại';
    }
    users[username] = password;
    await _saveUsers(users);
    return null;
  }

  /// Kiểm tra đăng nhập với tài khoản đã đăng ký trong shared_preferences.
  /// Trả về true nếu đúng tài khoản/mật khẩu.
  Future<bool> login(String username, String password) async {
    final users = await _loadUsers();
    if (!users.containsKey(username)) return false;
    final isValid = users[username] == password;
    if (isValid) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentUserKey, username);
    }
    return isValid;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  Future<String?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }
}
