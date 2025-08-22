import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:task_manager/models/task.dart';

@immutable
class Category {
  final String id;
  final String title;
  final int priority;
  final double? positionX;
  final double? positionY;

  Category({
    required this.id,
    required this.title,
    required this.priority,
    this.positionX,
    this.positionY,
  });

  Category copyWith({
    String? id,
    String? title,
    int? priority,
    double? positionX,
    double? positionY,
  }) {
    return Category(
      id: id ?? this.id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      positionX: positionX ?? this.positionX,
      positionY: positionY ?? this.positionY,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'priority': priority,
    'positionX': positionX,
    'positionY': positionY,
  };

  static Category fromMap(Map<String, Object?> map) {
    return Category(
      id: map['id'] as String,
      title: map['title'] as String,
      priority: map['priority'] as int,
      positionX: map['positionX'] as double?,
      positionY: map['positionY'] as double?,
    );
  }
}
