import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../models/task_model.dart';

part 'tasks_event.dart';
part 'tasks_state.dart';

class TasksBloc extends Bloc<TasksEvent, TasksState> {
  TasksBloc(TasksState initialState) : super(initialState) {
    on<TasksInitialEvent>(_onInitialize);
    on<AddTaskEvent>(_onAddTask);
    on<UpdateTaskEvent>(_onUpdateTask);
    on<ToggleTaskEvent>(_onToggleTask);
    on<DeleteTaskEvent>(_onDeleteTask);
  }

  void _onInitialize(
    TasksInitialEvent event,
    Emitter<TasksState> emit,
  ) {
    // Initialize with some sample tasks
    final sampleTasks = [
      TaskModel(
        id: const Uuid().v4(),
        title: 'Welcome to Task Manager',
        description: 'This is your first task. You can edit or delete it.',
        isCompleted: false,
        createdAt: DateTime.now(),
      ),
    ];
    emit(state.copyWith(tasks: sampleTasks));
  }

  void _onAddTask(
    AddTaskEvent event,
    Emitter<TasksState> emit,
  ) {
    final newTask = TaskModel(
      id: const Uuid().v4(),
      title: event.title,
      description: event.description,
      dueDate: event.dueDate,
      isCompleted: false,
      createdAt: DateTime.now(),
    );

    final updatedTasks = List<TaskModel>.from(state.tasks)..add(newTask);
    emit(state.copyWith(tasks: updatedTasks));
  }

  void _onUpdateTask(
    UpdateTaskEvent event,
    Emitter<TasksState> emit,
  ) {
    final updatedTasks = state.tasks.map((task) {
      if (task.id == event.taskId) {
        return task.copyWith(
          title: event.title,
          description: event.description,
          dueDate: event.dueDate,
        );
      }
      return task;
    }).toList();

    emit(state.copyWith(tasks: updatedTasks));
  }

  void _onToggleTask(
    ToggleTaskEvent event,
    Emitter<TasksState> emit,
  ) {
    final updatedTasks = state.tasks.map((task) {
      if (task.id == event.taskId) {
        return task.copyWith(isCompleted: !task.isCompleted);
      }
      return task;
    }).toList();

    emit(state.copyWith(tasks: updatedTasks));
  }

  void _onDeleteTask(
    DeleteTaskEvent event,
    Emitter<TasksState> emit,
  ) {
    final updatedTasks = state.tasks.where((task) => task.id != event.taskId).toList();
    emit(state.copyWith(tasks: updatedTasks));
  }
}



