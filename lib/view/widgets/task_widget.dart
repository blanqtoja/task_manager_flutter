import 'package:flutter/material.dart';
import 'package:task_manager/models/task.dart';
import 'package:intl/intl.dart';

class TaskWidget extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;

  const TaskWidget({Key? key, required this.task, required this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        elevation: 2,
        child: ListTile(
          title: Text(
            task.title,
            style: TextStyle(
              decoration: task.isDone ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: Text(
            'Termin: ${DateFormat('dd-MM-yyyy').format(task.deadline)}',
          ),
          trailing: Icon(
            task.isDone ? Icons.check_circle_outline : Icons.pending_actions,
            color: task.isDone ? Colors.green : Colors.orange,
          ),
        ),
      ),
    );
  }
}
