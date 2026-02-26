import 'package:injectable/injectable.dart';
import 'package:taskflow/features/tasks/data/datasources/task_remote_datasource.dart';
import 'package:taskflow/features/tasks/data/models/task_model.dart';
import 'package:taskflow/features/tasks/domain/entities/task_entity.dart';
import 'package:taskflow/features/tasks/domain/repositories/task_repository.dart';

@LazySingleton(as: TaskRepository)
class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource _dataSource;
  TaskRepositoryImpl(this._dataSource);

  @override
  Future<List<TaskEntity>> getTasks() => _dataSource.getTasks();

  @override
  Future<TaskEntity> getTaskById(String id) => _dataSource.getTaskById(id);

  @override
  Future<TaskEntity> createTask(TaskEntity task) =>
      _dataSource.createTask(TaskModel.fromEntity(task));

  @override
  Future<TaskEntity> updateTask(TaskEntity task) =>
      _dataSource.updateTask(TaskModel.fromEntity(task));

  @override
  Future<void> deleteTask(String id) => _dataSource.deleteTask(id);
}
