import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import 'package:taskflow/core/errors/failures.dart';
import 'package:taskflow/core/network/dio_client.dart';
import 'package:taskflow/features/tasks/data/models/task_model.dart';

@lazySingleton
class TaskRemoteDataSource {
  final DioClient _client;
  final _uuid = const Uuid();
  // Local cache for create/update/delete since JSONPlaceholder doesn't persist
  final List<TaskModel> _localTasks = [];
  bool _loaded = false;

  TaskRemoteDataSource(this._client);

  Future<List<TaskModel>> getTasks() async {
    try {
      if (_loaded && _localTasks.isNotEmpty) return List.from(_localTasks);
      final response = await _client.dio.get('/todos', queryParameters: {'_limit': 20});
      final List data = response.data as List;
      _localTasks.clear();
      _localTasks.addAll(data.map((j) => TaskModel.fromJson(j as Map<String, dynamic>)));
      _loaded = true;
      return List.from(_localTasks);
    } on DioException catch (e) {
      throw NetworkFailure(e.message ?? 'Failed to load tasks');
    }
  }

  Future<TaskModel> getTaskById(String id) async {
    try {
      final local = _localTasks.where((t) => t.id == id).firstOrNull;
      if (local != null) return local;
      final response = await _client.dio.get('/todos/$id');
      return TaskModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw NetworkFailure(e.message ?? 'Failed to load task');
    }
  }

  Future<TaskModel> createTask(TaskModel task) async {
    try {
      final response = await _client.dio.post('/todos', data: task.toJson());
      // JSONPlaceholder returns id=201 for all posts; use our uuid
      final newTask = TaskModel(
        id: _uuid.v4(),
        title: task.title,
        description: task.description,
        status: task.status,
        dueDate: task.dueDate,
        createdAt: DateTime.now(),
      );
      _localTasks.insert(0, newTask);
      return newTask;
    } on DioException catch (e) {
      throw NetworkFailure(e.message ?? 'Failed to create task');
    }
  }

  Future<TaskModel> updateTask(TaskModel task) async {
    try {
      await _client.dio.put('/todos/${task.id}', data: task.toJson());
      final index = _localTasks.indexWhere((t) => t.id == task.id);
      if (index != -1) _localTasks[index] = task;
      return task;
    } on DioException catch (e) {
      throw NetworkFailure(e.message ?? 'Failed to update task');
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _client.dio.delete('/todos/$id');
      _localTasks.removeWhere((t) => t.id == id);
    } on DioException catch (e) {
      throw NetworkFailure(e.message ?? 'Failed to delete task');
    }
  }
}
