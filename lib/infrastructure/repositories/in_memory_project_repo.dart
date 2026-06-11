import 'package:task_manager_ynov/domain/entities/project.dart';
import 'package:task_manager_ynov/domain/repositories/project_repository.dart';

class InMemoryProjectRepo implements ProjectRepository {
  final List<Project> _projects;

  InMemoryProjectRepo({required List<Project> initialProjects})
      : _projects = List<Project>.from(initialProjects);

  @override
  Future<List<Project>> getAll() async => List.unmodifiable(_projects);

  @override
  Future<void> add(Project project) async => _projects.add(project);

  @override
  Future<void> update(Project project) async {
    final projectIndex = _projects.indexWhere((item) => item.id == project.id);
    if (projectIndex == -1) {
      throw StateError('Project with id ${project.id} not found');
    }
    _projects[projectIndex] = project;
  }

  @override
  Future<void> delete(String id) async => _projects.removeWhere((item) => item.id == id);
}
