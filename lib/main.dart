import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_ynov/presentation/app.dart';

void main() {
  runApp(const ProviderScope(child: TaskManagerApp()));
}
