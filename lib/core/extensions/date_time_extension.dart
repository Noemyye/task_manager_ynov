extension DateTimeExtension on DateTime {
  String formatDate() {
    return '$day/${month.toString().padLeft(2, '0')}/${year.toString().substring(2)}';
  }

  String formatDateFr() {
    const months = [
      'janvier',
      'fevrier',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'aout',
      'septembre',
      'octobre',
      'novembre',
      'decembre',
    ];
    return '$day ${months[month - 1]} $year';
  }

  bool isOverdue() {
    return isBefore(DateTime.now()) && !isSameDay(DateTime.now());
  }

  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  bool isToday() {
    final now = DateTime.now();
    return isSameDay(now);
  }

  bool isTomorrow() {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return isSameDay(tomorrow);
  }

  bool isThisWeek() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));
    return !isBefore(weekStart) && isBefore(weekEnd);
  }
}
