import 'package:task_manager_ynov/domain/entities/project.dart';

abstract class ProjectRepository {
  Future<List<Project>> getAll();
  Future<void> add(Project project);
  Future<void> update(Project project);
  Future<void> delete(String id);
}
