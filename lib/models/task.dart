import 'package:flutter/foundation.dart';

class Task {
  // ID duy nhất cho mỗi task, dùng làm Key cho Dismissible (swipe-to-delete)
  // để Flutter xác định đúng widget cần xoá, tránh nhầm lẫn khi nhiều task
  // có cùng tiêu đề.
  final String id;
  String title;
  bool isCompleted;

  Task({
    String? id,
    required this.title,
    this.isCompleted = false,
  }) : id = id ?? UniqueKey().toString();

  // Convert Task -> Map để lưu xuống shared_preferences (dạng JSON string)
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isCompleted': isCompleted,
      };

  // Convert Map (đọc từ local storage hoặc API) -> Task
  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String?,
        title: json['title'] as String,
        isCompleted: json['isCompleted'] as bool? ?? false,
      );

  // Map dữ liệu từ API dummyjson.com/todos (field "todo", "completed")
  // sang đúng model Task (title, isCompleted) theo yêu cầu đề bài
  factory Task.fromApiTodo(Map<String, dynamic> json) => Task(
        title: json['todo'] as String,
        isCompleted: json['completed'] as bool? ?? false,
      );
}
