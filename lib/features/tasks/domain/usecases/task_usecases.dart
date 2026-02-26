import 'package:injectable/injectable.dart';
import 'package:taskflow/features/tasks/domain/entities/task_entity.dart';
import 'package:taskflow/features/tasks/domain/repositories/task_repository.dart';

@injectable
class GetTasksUseCase {
  final TaskRepository _repository;
  GetTasksUseCase(this._repository);
  Future<List<TaskEntity>> call() => _repository.getTasks();
}

@injectable
class GetTaskByIdUseCase {
  final TaskRepository _repository;
  GetTaskByIdUseCase(this._repository);
  Future<TaskEntity> call(String id) => _repository.getTaskById(id);
}

@injectable
class CreateTaskUseCase {
  final TaskRepository _repository;
  CreateTaskUseCase(this._repository);
  Future<TaskEntity> call(TaskEntity task) => _repository.createTask(task);
}

@injectable
class UpdateTaskUseCase {
  final TaskRepository _repository;
  UpdateTaskUseCase(this._repository);
  Future<TaskEntity> call(TaskEntity task) => _repository.updateTask(task);
}

@injectable
class DeleteTaskUseCase {
  final TaskRepository _repository;
  DeleteTaskUseCase(this._repository);
  Future<void> call(String id) => _repository.deleteTask(id);
}
