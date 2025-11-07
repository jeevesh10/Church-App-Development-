part of 'tasks_bloc.dart';

abstract class TasksEvent extends Equatable {
  const TasksEvent();

  @override
  List<Object?> get props => [];
}

class TasksInitialEvent extends TasksEvent {}

class AddTaskEvent extends TasksEvent {
  final String title;
  final String description;
  final DateTime? dueDate;

  const AddTaskEvent({
    required this.title,
    required this.description,
    required this.dueDate,
  });

  @override
  List<Object?> get props => [title, description, dueDate];
}

class UpdateTaskEvent extends TasksEvent {
  final String taskId;
  final String title;
  final String description;
  final DateTime? dueDate;

  const UpdateTaskEvent({
    required this.taskId,
    required this.title,
    required this.description,
    required this.dueDate,
  });

  @override
  List<Object?> get props => [taskId, title, description, dueDate];
}

class ToggleTaskEvent extends TasksEvent {
  final String taskId;

  const ToggleTaskEvent({required this.taskId});

  @override
  List<Object> get props => [taskId];
}

class DeleteTaskEvent extends TasksEvent {
  final String taskId;

  const DeleteTaskEvent({required this.taskId});

  @override
  List<Object> get props => [taskId];
}

