import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

@immutable
class Task {
  final String id;
  final String categoryId;
  final String title;
  final String? description;
  final DateTime deadline;
  final bool isDone;
  final DateTime createdAt;
  final DateTime? completedAt;

  Task({
    String? id,
    required this.categoryId,
    required this.title,
    this.description,
    required this.deadline,
    this.isDone = false,
    DateTime? createdAt,
    this.completedAt,
  }) : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Task copyWith({
    String? id,
    String? categoryId,
    String? title,
    String? description,
    DateTime? deadline,
    bool? isDone,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return Task(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'categoryId': categoryId,
    'title': title,
    'description': description,
    'deadline': deadline.millisecondsSinceEpoch,
    'is_done': isDone ? 1 : 0,
    'created_at': createdAt.millisecondsSinceEpoch,
    'completed_at': completedAt?.millisecondsSinceEpoch,
  };

  static Task fromMap(Map<String, Object?> map) {
    final int deadlineMs = (map['deadline'] as int);
    final int createdMs = (map['created_at'] as int);
    final Object? completedRaw = map['completed_at'];
    return Task(
      id: map['id'] as String,
      categoryId: map['categoryId'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      deadline: DateTime.fromMillisecondsSinceEpoch(deadlineMs),
      isDone: (map['is_done'] as int) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdMs),
      completedAt: completedRaw == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(completedRaw as int),
    );
  }
}
