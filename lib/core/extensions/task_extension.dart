import 'package:task_manager_ynov/core/extensions/date_time_extension.dart';
import 'package:task_manager_ynov/domain/entities/task.dart';

extension TaskExtension on Task {
  bool matchesSearchQuery(String query) {
    if (query.isEmpty) return true;
    final lowerQuery = query.toLowerCase();
    return title.toLowerCase().contains(lowerQuery) ||
        description.toLowerCase().contains(lowerQuery);
  }

  bool isOverdue() {
    if (dueDate == null) return false;
    return dueDate!.isOverdue();
  }

  bool isDueToday() {
    if (dueDate == null) return false;
    return dueDate!.isToday();
  }

  bool isDueTomorrow() {
    if (dueDate == null) return false;
    return dueDate!.isTomorrow();
  }

  bool isDueThisWeek() {
    if (dueDate == null) return false;
    return dueDate!.isThisWeek();
  }
}
