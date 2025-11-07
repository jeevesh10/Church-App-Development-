import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

/// Centralized task store so Tasks page and Home can stay in sync.
class TaskStore {
  TaskStore._internal();
  static final TaskStore instance = TaskStore._internal();

  /// Notifies listeners whenever tasks list changes.
  final ValueNotifier<int> notifier = ValueNotifier<int>(0);

  final List<TaskModel> _tasks = [];

  List<TaskModel> get tasks => List.unmodifiable(_tasks);

  /// Initialize with some sample tasks
  void initialize() {
    if (_tasks.isEmpty) {
      _tasks.addAll([
        TaskModel(
          id: const Uuid().v4(),
          title: 'Welcome to Task Manager',
          description: 'This is your first task. You can edit or delete it.',
          isCompleted: false,
          createdAt: DateTime.now(),
        ),
        TaskModel(
          id: const Uuid().v4(),
          title: 'Church Service Preparation',
          description: 'Prepare materials for Sunday service',
          isCompleted: false,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        TaskModel(
          id: const Uuid().v4(),
          title: 'Meeting with Pastor',
          description: 'Discuss upcoming events and activities',
          isCompleted: true,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ]);
      notifier.value++;
      print('TaskStore initialized with ${_tasks.length} tasks');
    }
  }

  void addTask({
    required String title,
    required String description,
    DateTime? dueDate,
    String? groupCode,
    String? createdBy,
  }) {
    final newTask = TaskModel(
      id: const Uuid().v4(),
      title: title,
      description: description,
      dueDate: dueDate,
      isCompleted: false,
      createdAt: DateTime.now(),
      groupCode: groupCode,
      createdBy: createdBy,
    );

    _tasks.add(newTask);
    notifier.value++;
    print('Task added: ${newTask.title}. Total tasks: ${_tasks.length}');
  }

  void updateTask({
    required String taskId,
    required String title,
    required String description,
    DateTime? dueDate,
  }) {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(
        title: title,
        description: description,
        dueDate: dueDate,
      );
      notifier.value++;
    }
  }

  void toggleTask(String taskId) {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(
        isCompleted: !_tasks[index].isCompleted,
      );
      notifier.value++;
    }
  }

  void deleteTask(String taskId) {
    _tasks.removeWhere((task) => task.id == taskId);
    notifier.value++;
  }

  /// Returns tasks for today
  List<TaskModel> getTodayTasks() {
    final today = DateTime.now();
    return _tasks.where((task) {
      if (task.dueDate == null) return false;
      return task.dueDate!.year == today.year &&
             task.dueDate!.month == today.month &&
             task.dueDate!.day == today.day;
    }).toList();
  }

  /// Returns upcoming tasks (today and future)
  List<TaskModel> getUpcomingTasks() {
    final today = DateTime.now();
    return _tasks.where((task) {
      if (task.dueDate == null) return false;
      return !task.dueDate!.isBefore(today);
    }).toList();
  }

  /// Returns task statistics
  Map<String, int> getTaskStats() {
    final total = _tasks.length;
    final completed = _tasks.where((task) => task.isCompleted).length;
    final pending = total - completed;
    
    return {
      'total': total,
      'completed': completed,
      'pending': pending,
    };
  }

  /// Returns tasks visible to the user (personal + group tasks they're member of)
  List<TaskModel> getVisibleTasks(String currentUser, List<String> memberGroupCodes) {
    return _tasks.where((task) {
      // Personal task (no group)
      if (task.groupCode == null) return true;
      // Group task where user is a member
      return memberGroupCodes.contains(task.groupCode);
    }).toList();
  }

  /// Returns tasks for a specific group
  List<TaskModel> getGroupTasks(String groupCode) {
    return _tasks.where((task) => task.groupCode == groupCode).toList();
  }
}

class TaskModel {
  final String id;
  final String title;
  final String description;
  final DateTime? dueDate;
  final bool isCompleted;
  final DateTime createdAt;
  final String? groupCode; // If set, this task belongs to a group
  final String? createdBy; // User who created the task

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    this.dueDate,
    required this.isCompleted,
    required this.createdAt,
    this.groupCode,
    this.createdBy,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
    DateTime? createdAt,
    String? groupCode,
    String? createdBy,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      groupCode: groupCode ?? this.groupCode,
      createdBy: createdBy ?? this.createdBy,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate?.millisecondsSinceEpoch,
      'isCompleted': isCompleted,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'groupCode': groupCode,
      'createdBy': createdBy,
    };
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      dueDate: json['dueDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['dueDate'] as int)
          : null,
      isCompleted: json['isCompleted'] as bool,
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
      groupCode: json['groupCode'] as String?,
      createdBy: json['createdBy'] as String?,
    );
  }
}
