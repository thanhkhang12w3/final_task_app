import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class StorageService {
  static const String _tasksKey = 'tasks_list';

  /// Lưu toàn bộ danh sách Task xuống bộ nhớ máy (dạng JSON string)
  Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonList =
        tasks.map((task) => jsonEncode(task.toJson())).toList();
    await prefs.setStringList(_tasksKey, jsonList);
  }

  /// Đọc danh sách Task đã lưu, trả về [] nếu chưa có dữ liệu
  Future<List<Task>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? jsonList = prefs.getStringList(_tasksKey);
    if (jsonList == null) return [];
    return jsonList
        .map((jsonStr) => Task.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>))
        .toList();
  }

  /// Kiểm tra xem đã từng có dữ liệu lưu trước đó chưa
  /// (dùng để quyết định có cần gọi API lấy task mẫu lần đầu hay không)
  Future<bool> hasSavedTasks() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_tasksKey);
  }
}
