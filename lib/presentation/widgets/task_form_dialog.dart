import 'package:flutter/material.dart';
import 'package:task_manager_ynov/domain/entities/project.dart';
import 'package:task_manager_ynov/domain/entities/task.dart';

class TaskFormDialog extends StatefulWidget {
  final Task? task;
  final List<Project> projects;
  final Function(Task) onSave;

  const TaskFormDialog({
    super.key,
    this.task,
    required this.projects,
    required this.onSave,
  });

  @override
  State<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<TaskFormDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late GlobalKey<FormState> _formKey;

  TaskPriority _selectedPriority = TaskPriority.medium;
  TaskState _selectedState = TaskState.todo;
  String? _selectedProjectId;
  DateTime? _selectedDueDate;

  @override
  void initState() {
    super.initState();
    _formKey = GlobalKey<FormState>();

    if (widget.task != null) {
      _titleController = TextEditingController(text: widget.task!.title);
      _descriptionController = TextEditingController(text: widget.task!.description);
      _selectedPriority = widget.task!.priority;
      _selectedState = widget.task!.state;
      _selectedProjectId = widget.task!.projectId;
      _selectedDueDate = widget.task!.dueDate;
    } else {
      _titleController = TextEditingController();
      _descriptionController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      final task = Task(
        id: widget.task?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        description: _descriptionController.text,
        state: _selectedState,
        priority: _selectedPriority,
        createdAt: widget.task?.createdAt ?? DateTime.now(),
        dueDate: _selectedDueDate,
        projectId: _selectedProjectId,
      );

      widget.onSave(task);
      Navigator.of(context).pop();
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        _selectedDueDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.task != null ? 'Modifier la tache' : 'Nouvelle tache'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Titre *',
                  hintText: 'Entrez le titre de la tache',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le titre est obligatoire';
                  }
                  if (value.length < 3) {
                    return 'Le titre doit contenir au moins 3 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Entrez la description (optionnel)',
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TaskPriority>(
                initialValue: _selectedPriority,
                decoration: const InputDecoration(
                  labelText: 'Priorite',
                  prefixIcon: Icon(Icons.flag),
                ),
                items: TaskPriority.values.map((priority) {
                  String label = '';
                  switch (priority) {
                    case TaskPriority.critical:
                      label = 'Critique';
                      break;
                    case TaskPriority.high:
                      label = 'Haute';
                      break;
                    case TaskPriority.medium:
                      label = 'Moyenne';
                      break;
                    case TaskPriority.low:
                      label = 'Basse';
                      break;
                  }
                  return DropdownMenuItem(
                    value: priority,
                    child: Text(label),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPriority = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TaskState>(
                initialValue: _selectedState,
                decoration: const InputDecoration(
                  labelText: 'Statut',
                  prefixIcon: Icon(Icons.check_circle),
                ),
                items: TaskState.values.map((state) {
                  String label = '';
                  switch (state) {
                    case TaskState.todo:
                      label = 'A faire';
                      break;
                    case TaskState.inProgress:
                      label = 'En cours';
                      break;
                    case TaskState.done:
                      label = 'Terminee';
                      break;
                  }
                  return DropdownMenuItem(
                    value: state,
                    child: Text(label),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedState = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedProjectId,
                decoration: const InputDecoration(
                  labelText: 'Projet',
                  prefixIcon: Icon(Icons.folder),
                ),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('Pas de projet'),
                  ),
                  ...widget.projects.map((project) {
                    return DropdownMenuItem<String>(
                      value: project.id,
                      child: Text(project.name),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedProjectId = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _selectedDueDate != null
                          ? 'Date: ${_selectedDueDate!.toString().split(' ')[0]}'
                          : 'Pas de date d\'echeance',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: _selectDate,
                  ),
                  if (_selectedDueDate != null)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _selectedDueDate = null;
                        });
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: _saveTask,
          child: Text(widget.task != null ? 'Modifier' : 'Creer'),
        ),
      ],
    );
  }
}
