import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/quote_banner.dart';
import '../widgets/task_tile.dart';

enum _TaskLoadStatus { loading, success, error }

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  late final getData = ModalRoute.of(context)!.settings.arguments as String;
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  List<Task> _tasks = [];
  _TaskLoadStatus _status = _TaskLoadStatus.loading;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _initTasks();
  }

  Future<void> _initTasks() async {
    setState(() => _status = _TaskLoadStatus.loading);
    try {
      final hasSaved = await _storageService.hasSavedTasks();

      List<Task> tasks;
      if (hasSaved) {
        tasks = await _storageService.loadTasks();
      } else {
        tasks = await _apiService.fetchInitialTasks(limit: 10);
        await _storageService.saveTasks(tasks);
      }

      setState(() {
        _tasks = tasks;
        _status = _TaskLoadStatus.success;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _status = _TaskLoadStatus.error;
      });
    }
  }

  Future<void> _toggleTask(int index, bool? value) async {
    setState(() {
      _tasks[index].isCompleted = value ?? false;
    });
    await _storageService.saveTasks(_tasks);
  }

  Future<void> _deleteTask(int index) async {
    final removedTask = _tasks[index];

    setState(() {
      _tasks.removeAt(index);
    });
    await _storageService.saveTasks(_tasks);

    if (!mounted) return;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceElevated,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        duration: const Duration(seconds: 3),
        content: Text(
          'Đã xoá "${removedTask.title}"',
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13.5),
        ),
        action: SnackBarAction(
          label: 'Hoàn tác',
          textColor: AppColors.accent,
          onPressed: () async {
            setState(() {
              _tasks.insert(index, removedTask);
            });
            await _storageService.saveTasks(_tasks);
          },
        ),
      ),
    );
  }

  Future<void> _goToAddTask() async {
    final newTask = await Navigator.of(context).pushNamed('/add-task');
    if (newTask != null && newTask is Task) {
      setState(() {
        _tasks.add(newTask);
      });
      await _storageService.saveTasks(_tasks);
    }
  }

  int get _completedCount => _tasks.where((t) => t.isCompleted).length;

  @override
  Widget build(BuildContext context) {
    final total = _tasks.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: AnimatedTextKit(repeatForever: true, animatedTexts: [
          TypewriterAnimatedText('Xin chào ${getData.toUpperCase()}',
              speed: const Duration(milliseconds: 100)),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded,
                color: AppColors.textSecondary, size: 21),
            onPressed: _initTasks,
            tooltip: 'Tải lại',
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(28),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                total == 0
                    ? 'Chưa có công việc nào'
                    : '$_completedCount / $total đã hoàn thành',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          const QuoteBanner(),
          const SizedBox(height: 2),
          Expanded(child: _buildTaskList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _goToAddTask,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildTaskList() {
    switch (_status) {
      case _TaskLoadStatus.loading:
        return const Center(
          child: CircularProgressIndicator(
            color: AppColors.accent,
            strokeWidth: 2,
          ),
        );

      case _TaskLoadStatus.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off_rounded,
                    size: 32, color: AppColors.textTertiary),
                const SizedBox(height: 16),
                Text(
                  _errorMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: _initTasks,
                  icon: const Icon(Icons.refresh_rounded,
                      size: 16, color: AppColors.accent),
                  label: const Text('Thử lại',
                      style: TextStyle(color: AppColors.accent)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.accent),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

      case _TaskLoadStatus.success:
        if (_tasks.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_rounded,
                      size: 32, color: AppColors.textTertiary),
                  SizedBox(height: 16),
                  Text(
                    'Chưa có công việc nào',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Nhấn nút + để thêm công việc mới',
                    style: TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 100, top: 6),
          itemCount: _tasks.length,
          itemBuilder: (context, index) {
            final task = _tasks[index];
            return Dismissible(
              key: ValueKey(task.id),
              direction: DismissDirection.endToStart,
              background: _buildDeleteBackground(),
              confirmDismiss: (_) => _confirmDelete(context, task.title),
              onDismissed: (_) => _deleteTask(index),
              child: TaskTile(
                task: task,
                onChanged: (value) => _toggleTask(index, value),
              ),
            );
          },
        );
    }
  }

  // Nền đỏ + icon thùng rác hiện ra khi người dùng vuốt task sang trái
  Widget _buildDeleteBackground() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      alignment: Alignment.centerRight,
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: const Icon(
        Icons.delete_outline_rounded,
        color: AppColors.error,
        size: 22,
      ),
    );
  }

  // Hộp thoại xác nhận trước khi xoá hẳn, tránh xoá nhầm khi vuốt tay
  Future<bool> _confirmDelete(BuildContext context, String title) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Xoá công việc?',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 17),
        ),
        content: Text(
          '"$title" sẽ bị xoá khỏi danh sách.',
          style:
              const TextStyle(color: AppColors.textSecondary, fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Huỷ',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Xoá',
              style: TextStyle(
                  color: AppColors.error, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
