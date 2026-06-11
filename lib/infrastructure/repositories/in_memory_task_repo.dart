import 'package:task_manager_ynov/domain/repositories/task_repository.dart';
import 'package:task_manager_ynov/domain/entities/task.dart';

class InMemoryTaskRepo implements TaskRepository {
  final List<Task> _tasks;

  InMemoryTaskRepo({List<Task>? initialTasks})
      : _tasks = initialTasks != null ? List<Task>.from(initialTasks) : [];

  @override
  Future<List<Task>> getAll() async => List.unmodifiable(_tasks);

  @override
  Future<void> add(Task task) async => _tasks.add(task);

  @override
  Future<void> update(Task task) async {
    final taskIndex = _tasks.indexWhere((existingTask) => existingTask.id == task.id);
    if (taskIndex == -1) {
      throw StateError('Task with id ${task.id} not found');
    }
    _tasks[taskIndex] = task;
  }

  @override
  Future<void> delete(String id) async => _tasks.removeWhere((t) => t.id == id);
}