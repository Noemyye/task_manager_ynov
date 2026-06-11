import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_manager_ynov/domain/entities/project.dart';
import 'package:task_manager_ynov/domain/repositories/project_repository.dart';
import 'package:task_manager_ynov/domain/repositories/task_repository.dart';
import 'package:task_manager_ynov/domain/entities/task.dart';
import 'package:task_manager_ynov/infrastructure/data/in_memory_seed_data.dart';
import 'package:task_manager_ynov/infrastructure/repositories/in_memory_project_repo.dart';
import 'package:task_manager_ynov/infrastructure/repositories/in_memory_task_repo.dart';

part 'task_providers.g.dart';

@riverpod
TaskRepository taskRepository(Ref ref) {
  return InMemoryTaskRepo(initialTasks: InMemorySeedData.buildTasks());
}

@riverpod
ProjectRepository projectRepository(Ref ref) {
  return InMemoryProjectRepo(initialProjects: InMemorySeedData.buildProjects());
}

final projectListProvider = FutureProvider<List<Project>>((ref) async {
  final repository = ref.read(projectRepositoryProvider);
  return repository.getAll();
});

class TaskController extends AsyncNotifier<List<Task>> {
  @override
  Future<List<Task>> build() async {
    final repository = ref.read(taskRepositoryProvider);
    return repository.getAll();
  }

  Future<void> saveTask(Task task) async {
    final repository = ref.read(taskRepositoryProvider);
    final currentTasks = await repository.getAll();
    final taskExists = currentTasks.any((item) => item.id == task.id);
    if (taskExists) {
      await repository.update(task);
    } else {
      await repository.add(task);
    }
    state = AsyncData(await repository.getAll());
  }

  Future<void> deleteTask(String taskId) async {
    final repository = ref.read(taskRepositoryProvider);
    await repository.delete(taskId);
    state = AsyncData(await repository.getAll());
  }
}

final taskControllerProvider = AsyncNotifierProvider<TaskController, List<Task>>(
  TaskController.new,
);