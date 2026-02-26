part of 'task_bloc.dart';

abstract class TaskState extends Equatable {
  @override
  List<Object?> get props => [];
}

class TaskInitial extends TaskState {}
class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<TaskEntity> tasks;
  final List<TaskEntity> allTasks;
  final TaskFilter filter;
  final TaskSort sort;
  final String? lastCreatedId;
  final TaskEntity? lastDeletedTask;

  TaskLoaded({
    required this.tasks,
    required this.allTasks,
    required this.filter,
    required this.sort,
    this.lastCreatedId,
    this.lastDeletedTask,
  });

  @override
  List<Object?> get props => [tasks, filter, sort, lastCreatedId, lastDeletedTask];
}

class TaskError extends TaskState {
  final String message;
  TaskError(this.message);
  @override
  List<Object?> get props => [message];
}
