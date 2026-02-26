import 'package:taskflow/features/tasks/domain/entities/task_entity.dart';

class TaskModel extends TaskEntity {
  const TaskModel({
    required super.id,
    required super.title,
    required super.description,
    required super.status,
    required super.dueDate,
    required super.createdAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    // JSONPlaceholder /todos returns: {id, userId, title, completed}
    // We enrich with generated description, dueDate, createdAt
    final id = json['id'].toString();
    final completed = json['completed'] as bool? ?? false;
    final title = json['title'] as String;

    // Generate a consistent dueDate seeded by the task id
    final daysOffset = (json['id'] as int? ?? 0) % 14 - 3;
    final dueDate = DateTime.now().add(Duration(days: daysOffset));

    return TaskModel(
      id: id,
      title: title,
      description:
          'Task #$id — ${completed ? 'This task has been completed.' : 'This task is awaiting completion.'}',
      status: completed ? TaskStatus.completed : _statusFromId(json['id'] as int? ?? 0),
      dueDate: dueDate,
      createdAt: DateTime.now().subtract(Duration(days: (json['id'] as int? ?? 0) % 30)),
    );
  }

  static TaskStatus _statusFromId(int id) {
    if (id % 3 == 0) return TaskStatus.inProgress;
    return TaskStatus.pending;
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'completed': status == TaskStatus.completed,
      'userId': 1,
    };
  }

  factory TaskModel.fromEntity(TaskEntity entity) {
    return TaskModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      status: entity.status,
      dueDate: entity.dueDate,
      createdAt: entity.createdAt,
    );
  }
}
