import 'package:task_manager_ynov/domain/entities/project.dart';
import 'package:task_manager_ynov/domain/entities/task.dart';

class InMemorySeedData {
  static List<Project> buildProjects() => const [
        Project(id: '1', name: 'Project 1', color: 'blue'),
        Project(id: '2', name: 'Project 2', color: 'red'),
        Project(id: '3', name: 'Project 3', color: 'green'),
      ];

  static List<Task> buildTasks() {
    final now = DateTime.now();
    return [
      Task(
        id: '1',
        title: 'Task 1',
        description: 'Description for Task 1',
        state: TaskState.todo,
        priority: TaskPriority.high,
        createdAt: now,
        projectId: '1',
        dueDate: now.add(const Duration(days: 1)),
      ),
      Task(
        id: '2',
        title: 'Task 2',
        description: 'Description for Task 2',
        state: TaskState.todo,
        priority: TaskPriority.medium,
        createdAt: now,
        projectId: '1',
        dueDate: now.add(const Duration(days: 2)),
      ),
      Task(
        id: '3',
        title: 'Task 3',
        description: 'Description for Task 3',
        state: TaskState.inProgress,
        priority: TaskPriority.medium,
        createdAt: now,
        projectId: '1',
      ),
      Task(
        id: '4',
        title: 'Task 4',
        description: 'Description for Task 4',
        state: TaskState.done,
        priority: TaskPriority.low,
        createdAt: now,
        projectId: '2',
      ),
      Task(
        id: '5',
        title: 'Task 5',
        description: 'Description for Task 5',
        state: TaskState.todo,
        priority: TaskPriority.high,
        createdAt: now,
        projectId: '2',
        dueDate: now,
      ),
      Task(
        id: '6',
        title: 'Task 6',
        description: 'Description for Task 6',
        state: TaskState.inProgress,
        priority: TaskPriority.medium,
        createdAt: now,
        projectId: '2',
      ),
      Task(
        id: '7',
        title: 'Task 7',
        description: 'Description for Task 7',
        state: TaskState.todo,
        priority: TaskPriority.low,
        createdAt: now,
        projectId: '3',
      ),
      Task(
        id: '8',
        title: 'Task 8',
        description: 'Description for Task 8',
        state: TaskState.todo,
        priority: TaskPriority.medium,
        createdAt: now,
        projectId: '3',
      ),
    ];
  }
}
