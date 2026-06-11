import 'package:freezed_annotation/freezed_annotation.dart';

part 'task.freezed.dart';
part 'task.g.dart';

enum TaskState { todo, inProgress, done }
enum TaskPriority { low, medium, high, critical }

@freezed
abstract class Task with _$Task {
  const factory Task({
    required String id,
    required String title,
    @Default('') String description,
    @Default(TaskState.todo) TaskState state,
    @Default(TaskPriority.medium) TaskPriority priority,
    required DateTime createdAt,
    DateTime? dueDate,
    String? projectId,
  }) = _Task;

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
}
