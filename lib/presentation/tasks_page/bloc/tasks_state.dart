part of 'tasks_bloc.dart';

class TasksState extends Equatable {
  final List<TaskModel> tasks;
  final bool isLoading;

  const TasksState({
    this.tasks = const [],
    this.isLoading = false,
  });

  TasksState copyWith({
    List<TaskModel>? tasks,
    bool? isLoading,
  }) {
    return TasksState(
      tasks: tasks ?? this.tasks,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object> get props => [tasks, isLoading];
}

