part of 'task_bloc.dart';

abstract class TaskEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadTasksEvent extends TaskEvent {}
class RefreshTasksEvent extends TaskEvent {}

class CreateTaskEvent extends TaskEvent {
  final TaskEntity task;
  CreateTaskEvent(this.task);
  @override
  List<Object?> get props => [task];
}

class UpdateTaskEvent extends TaskEvent {
  final TaskEntity task;
  UpdateTaskEvent(this.task);
  @override
  List<Object?> get props => [task];
}

class DeleteTaskEvent extends TaskEvent {
  final String id;
  DeleteTaskEvent(this.id);
  @override
  List<Object?> get props => [id];
}

class FilterTasksEvent extends TaskEvent {
  final TaskFilter filter;
  FilterTasksEvent(this.filter);
  @override
  List<Object?> get props => [filter];
}

class SortTasksEvent extends TaskEvent {
  final TaskSort sort;
  SortTasksEvent(this.sort);
  @override
  List<Object?> get props => [sort];
}

class UndoDeleteEvent extends TaskEvent {
  final TaskEntity task;
  UndoDeleteEvent(this.task);
  @override
  List<Object?> get props => [task];
}
