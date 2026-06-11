import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_ynov/application/providers/task_providers.dart';
import 'package:task_manager_ynov/core/extensions/task_extension.dart';
import 'package:task_manager_ynov/domain/entities/project.dart';
import 'package:task_manager_ynov/domain/entities/task.dart';
import 'package:task_manager_ynov/presentation/widgets/task_card.dart';
import 'package:task_manager_ynov/presentation/widgets/task_form_dialog.dart';

class TaskManagerApp extends StatelessWidget {
  const TaskManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Manager',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Task Manager'),
    );
  }
}

enum NavigationSection { projects, today, week, settings }

class MyHomePage extends ConsumerStatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  ConsumerState<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends ConsumerState<MyHomePage> {
  NavigationSection _currentSection = NavigationSection.projects;
  String? _selectedProjectId;
  String _searchQuery = '';
  TaskState? _selectedState;

  List<Task> _getFilteredTasks(List<Task> allTasks) {
    var filtered = allTasks;
    final hasProjectSelection = _selectedProjectId != null;

    if (!hasProjectSelection && _currentSection == NavigationSection.today) {
      filtered = filtered.where((task) => task.isDueToday()).toList();
    } else if (!hasProjectSelection && _currentSection == NavigationSection.week) {
      filtered = filtered.where((task) => task.isDueThisWeek()).toList();
    }

    if (hasProjectSelection) {
      filtered = filtered.where((task) => task.projectId == _selectedProjectId).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((task) => task.matchesSearchQuery(_searchQuery)).toList();
    }

    if (_selectedState != null) {
      filtered = filtered.where((task) => task.state == _selectedState).toList();
    }

    return filtered;
  }

  void _showTaskFormDialog({Task? task}) {
    final projects = _projectsFromAsync(ref.read(projectListProvider));
    showDialog(
      context: context,
      builder: (context) => TaskFormDialog(
        task: task,
        projects: projects,
        onSave: (savedTask) async {
          await ref.read(taskControllerProvider.notifier).saveTask(savedTask);
        },
      ),
    );
  }

  void _deleteTask(String taskId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ?'),
        content: const Text('Cette action est irreversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(taskControllerProvider.notifier).deleteTask(taskId);
              if (!context.mounted) return;
              Navigator.of(context).pop();
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(taskControllerProvider);
    return Scaffold(
      body: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur: $error')),
        data: (tasks) => Row(
          children: [
            _buildSidebar(),
            Expanded(child: _buildMainContent(tasks)),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 280,
      color: Colors.grey[900],
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Task Manager',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  'v1.0',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[400],
                      ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.grey),
          _buildNavItem('Projets', Icons.folder, NavigationSection.projects),
          _buildNavItem('Aujourd\'hui', Icons.today, NavigationSection.today),
          _buildNavItem('Cette semaine', Icons.calendar_view_week, NavigationSection.week),
          _buildNavItem('Parametres', Icons.settings, NavigationSection.settings),
          const Spacer(),
          const Divider(color: Colors.grey),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '© 2026',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[400],
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(String label, IconData icon, NavigationSection section) {
    final isActive = _currentSection == section;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          setState(() {
            _currentSection = section;
            _selectedProjectId = null;
          });
        },
        child: Container(
          color: isActive ? Colors.blue : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent(List<Task> allTasks) {
    switch (_currentSection) {
      case NavigationSection.projects:
        return _buildProjectsListView(allTasks);
      case NavigationSection.today:
        return _buildSectionView('Aujourd\'hui', allTasks);
      case NavigationSection.week:
        return _buildSectionView('Cette semaine', allTasks);
      case NavigationSection.settings:
        return Center(
          child: Text(
            'Parametres',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        );
    }
  }

  Widget _buildProjectsListView(List<Task> allTasks) {
    final projects = _projectsFromAsync(ref.watch(projectListProvider));
    if (_selectedProjectId != null) {
      return _buildSectionView('Projet', allTasks);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Projets', style: Theme.of(context).textTheme.headlineSmall),
              ElevatedButton(
                onPressed: () {},
                child: const Text('+ Projet'),
              ),
            ],
          ),
        ),
        if (projects.isEmpty)
          Expanded(
            child: Center(
              child: Text(
                'Aucun projet',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final project = projects[index];
                final taskCount = allTasks.where((task) => task.projectId == project.id).length;
                return ListTile(
                  title: Text(project.name),
                  subtitle: Text('$taskCount taches'),
                  onTap: () {
                    setState(() {
                      _currentSection = NavigationSection.projects;
                      _selectedProjectId = project.id;
                    });
                  },
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildSectionView(String title, List<Task> allTasks) {
    final tasks = _getFilteredTasks(allTasks);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              ElevatedButton(
                onPressed: () => _showTaskFormDialog(),
                child: const Text('+ Tache'),
              ),
            ],
          ),
        ),
        _buildSearchBar(),
        _buildFilters(),
        Expanded(
          child: tasks.isEmpty
              ? const Center(child: Text('Aucune tache'))
              : ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) => _buildTaskTile(tasks[index]),
                ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: TextField(
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Rechercher...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            FilterChip(
              label: const Text('Tous'),
              selected: _selectedState == null,
              onSelected: (selected) {
                setState(() {
                  _selectedState = null;
                });
              },
            ),
            const SizedBox(width: 8),
            FilterChip(
              label: const Text('A faire'),
              selected: _selectedState == TaskState.todo,
              onSelected: (selected) {
                setState(() {
                  _selectedState = selected ? TaskState.todo : null;
                });
              },
            ),
            const SizedBox(width: 8),
            FilterChip(
              label: const Text('En cours'),
              selected: _selectedState == TaskState.inProgress,
              onSelected: (selected) {
                setState(() {
                  _selectedState = selected ? TaskState.inProgress : null;
                });
              },
            ),
            const SizedBox(width: 8),
            FilterChip(
              label: const Text('Terminee'),
              selected: _selectedState == TaskState.done,
              onSelected: (selected) {
                setState(() {
                  _selectedState = selected ? TaskState.done : null;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskTile(Task task) {
    final projects = _projectsFromAsync(ref.read(projectListProvider));
    Project? project;
    for (final item in projects) {
      if (item.id == task.projectId) {
        project = item;
        break;
      }
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: GestureDetector(
        onSecondaryTap: () => _showContextMenu(task),
        child: TaskCard(
          task: task,
          projectColor: project?.color,
        ),
      ),
    );
  }

  void _showContextMenu(Task task) {
    showMenu(
      context: context,
      position: const RelativeRect.fromLTRB(0, 0, 0, 0),
      items: [
        PopupMenuItem(
          onTap: () => _showTaskFormDialog(task: task),
          child: const Text('Modifier'),
        ),
        PopupMenuItem(
          onTap: () => _deleteTask(task.id),
          child: const Text('Supprimer'),
        ),
      ],
    );
  }

  List<Project> _projectsFromAsync(AsyncValue<List<Project>> asyncProjects) {
    return asyncProjects.maybeWhen(
      data: (projects) => projects,
      orElse: () => const <Project>[],
    );
  }
}
