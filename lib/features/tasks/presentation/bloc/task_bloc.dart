import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:taskflow/core/errors/failures.dart';
import 'package:taskflow/features/tasks/domain/entities/task_entity.dart';
import 'package:taskflow/features/tasks/domain/usecases/task_usecases.dart';

part 'task_event.dart';
part 'task_state.dart';

enum TaskFilter { all, pending, inProgress, completed, overdue }
enum TaskSort { dueDate, title, status }

@injectable
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final GetTasksUseCase _getTasks;
  final CreateTaskUseCase _createTask;
  final UpdateTaskUseCase _updateTask;
  final DeleteTaskUseCase _deleteTask;

  List<TaskEntity> _allTasks = [];
  TaskFilter _currentFilter = TaskFilter.all;
  TaskSort _currentSort = TaskSort.dueDate;

  TaskBloc(
    this._getTasks,
    this._createTask,
    this._updateTask,
    this._deleteTask,
  ) : super(TaskInitial()) {
    on<LoadTasksEvent>(_onLoad);
    on<RefreshTasksEvent>(_onRefresh);
    on<CreateTaskEvent>(_onCreate);
    on<UpdateTaskEvent>(_onUpdate);
    on<DeleteTaskEvent>(_onDelete);
    on<FilterTasksEvent>(_onFilter);
    on<SortTasksEvent>(_onSort);
    on<UndoDeleteEvent>(_onUndoDelete);
  }

  List<TaskEntity> _applyFilterAndSort(List<TaskEntity> tasks) {
    List<TaskEntity> filtered;
    switch (_currentFilter) {
      case TaskFilter.pending:
        filtered = tasks.where((t) => t.status == TaskStatus.pending && !t.isOverdue).toList();
        break;
      case TaskFilter.inProgress:
        filtered = tasks.where((t) => t.status == TaskStatus.inProgress).toList();
        break;
      case TaskFilter.completed:
        filtered = tasks.where((t) => t.status == TaskStatus.completed).toList();
        break;
      case TaskFilter.overdue:
        filtered = tasks.where((t) => t.isOverdue).toList();
        break;
      case TaskFilter.all:
      default:
        filtered = List.from(tasks);
    }

    switch (_currentSort) {
      case TaskSort.title:
        filtered.sort((a, b) => a.title.compareTo(b.title));
        break;
      case TaskSort.status:
        filtered.sort((a, b) => a.status.index.compareTo(b.status.index));
        break;
      case TaskSort.dueDate:
      default:
        filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    }
    return filtered;
  }

  Future<void> _onLoad(LoadTasksEvent event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      _allTasks = await _getTasks();
      emit(TaskLoaded(
        tasks: _applyFilterAndSort(_allTasks),
        filter: _currentFilter,
        sort: _currentSort,
        allTasks: _allTasks,
      ));
    } on NetworkFailure catch (e) {
      emit(TaskError(e.message));
    } catch (e) {
      emit(TaskError('Failed to load tasks. Please try again.'));
    }
  }

  Future<void> _onRefresh(RefreshTasksEvent event, Emitter<TaskState> emit) async {
    try {
      _allTasks = await _getTasks();
      emit(TaskLoaded(
        tasks: _applyFilterAndSort(_allTasks),
        filter: _currentFilter,
        sort: _currentSort,
        allTasks: _allTasks,
      ));
    } on NetworkFailure catch (e) {
      emit(TaskError(e.message));
    } catch (e) {
      emit(TaskError('Failed to refresh tasks.'));
    }
  }

  Future<void> _onCreate(CreateTaskEvent event, Emitter<TaskState> emit) async {
    try {
      final created = await _createTask(event.task);
      _allTasks.insert(0, created);
      emit(TaskLoaded(
        tasks: _applyFilterAndSort(_allTasks),
        filter: _currentFilter,
        sort: _currentSort,
        allTasks: _allTasks,
        lastCreatedId: created.id,
      ));
    } on NetworkFailure catch (e) {
      emit(TaskError(e.message));
    } catch (e) {
      emit(TaskError('Failed to create task.'));
    }
  }

  Future<void> _onUpdate(UpdateTaskEvent event, Emitter<TaskState> emit) async {
    try {
      final updated = await _updateTask(event.task);
      final idx = _allTasks.indexWhere((t) => t.id == updated.id);
      if (idx != -1) _allTasks[idx] = updated;
      emit(TaskLoaded(
        tasks: _applyFilterAndSort(_allTasks),
        filter: _currentFilter,
        sort: _currentSort,
        allTasks: _allTasks,
      ));
    } on NetworkFailure catch (e) {
      emit(TaskError(e.message));
    } catch (e) {
      emit(TaskError('Failed to update task.'));
    }
  }

  Future<void> _onDelete(DeleteTaskEvent event, Emitter<TaskState> emit) async {
    final deletedTask = _allTasks.firstWhere((t) => t.id == event.id,
        orElse: () => throw StateError('Task not found'));
    _allTasks.removeWhere((t) => t.id == event.id);
    emit(TaskLoaded(
      tasks: _applyFilterAndSort(_allTasks),
      filter: _currentFilter,
      sort: _currentSort,
      allTasks: _allTasks,
      lastDeletedTask: deletedTask,
    ));
    try {
      await _deleteTask(event.id);
    } catch (_) {
      // Optimistic delete — re-add on failure
      _allTasks.insert(0, deletedTask);
      emit(TaskLoaded(
        tasks: _applyFilterAndSort(_allTasks),
        filter: _currentFilter,
        sort: _currentSort,
        allTasks: _allTasks,
      ));
    }
  }

  void _onFilter(FilterTasksEvent event, Emitter<TaskState> emit) {
    _currentFilter = event.filter;
    if (state is TaskLoaded) {
      emit(TaskLoaded(
        tasks: _applyFilterAndSort(_allTasks),
        filter: _currentFilter,
        sort: _currentSort,
        allTasks: _allTasks,
      ));
    }
  }

  void _onSort(SortTasksEvent event, Emitter<TaskState> emit) {
    _currentSort = event.sort;
    if (state is TaskLoaded) {
      emit(TaskLoaded(
        tasks: _applyFilterAndSort(_allTasks),
        filter: _currentFilter,
        sort: _currentSort,
        allTasks: _allTasks,
      ));
    }
  }

  void _onUndoDelete(UndoDeleteEvent event, Emitter<TaskState> emit) {
    _allTasks.insert(0, event.task);
    emit(TaskLoaded(
      tasks: _applyFilterAndSort(_allTasks),
      filter: _currentFilter,
      sort: _currentSort,
      allTasks: _allTasks,
    ));
  }
}
