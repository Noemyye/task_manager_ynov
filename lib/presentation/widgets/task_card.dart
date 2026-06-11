import 'package:flutter/material.dart';
import 'package:task_manager_ynov/domain/entities/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final String? projectColor;

  const TaskCard({super.key, required this.task, this.projectColor});

  Color _getPriorityColor() {
    switch (task.priority) {
      case TaskPriority.critical:
        return Colors.red;
      case TaskPriority.high:
        return Colors.orange;
      case TaskPriority.medium:
        return Colors.yellow;
      case TaskPriority.low:
        return Colors.green;
    }
  }

  String _getPriorityLabel() {
    switch (task.priority) {
      case TaskPriority.critical:
        return 'Critique';
      case TaskPriority.high:
        return 'Haute';
      case TaskPriority.medium:
        return 'Moyenne';
      case TaskPriority.low:
        return 'Basse';
    }
  }

  String _getStateLabel() {
    switch (task.state) {
      case TaskState.todo:
        return 'A faire';
      case TaskState.inProgress:
        return 'En cours';
      case TaskState.done:
        return 'Terminee';
    }
  }

  Color _getColorFromString(String? colorName) {
    switch (colorName?.toLowerCase()) {
      case 'red':
        return Colors.red;
      case 'blue':
        return Colors.blue;
      case 'green':
        return Colors.green;
      case 'orange':
        return Colors.orange;
      case 'purple':
        return Colors.purple;
      case 'yellow':
        return Colors.yellow;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayColor = _getColorFromString(projectColor ?? 'grey');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 40,
                  decoration: BoxDecoration(
                    color: displayColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    task.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Tooltip(
                  message: _getPriorityLabel(),
                  child: Icon(
                    Icons.info,
                    color: _getPriorityColor(),
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (task.description.isNotEmpty)
              Text(
                task.description,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    if (task.dueDate != null) ...[
                      const Icon(Icons.calendar_today, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        task.dueDate.toString().split(' ')[0],
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
                Chip(label: Text(_getStateLabel())),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
