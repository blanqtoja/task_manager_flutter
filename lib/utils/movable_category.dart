import 'package:flutter/material.dart';
import 'package:task_manager/models/category.dart';
import 'package:task_manager/models/task.dart';

class MovableCategory {
  final Category category;
  Offset position;
  final List<Task>? tasks;

  MovableCategory({
    required this.category,
    required this.position,
    this.tasks,
  });
}
