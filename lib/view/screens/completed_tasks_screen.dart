import 'package:flutter/material.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/database_service.dart';
import 'package:intl/intl.dart';

class CompletedTasksScreen extends StatefulWidget {
  const CompletedTasksScreen({Key? key}) : super(key: key);

  @override
  _CompletedTasksScreenState createState() => _CompletedTasksScreenState();
}

class _CompletedTasksScreenState extends State<CompletedTasksScreen> {
  List<Task> _completedTasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCompletedTasks();
  }

  Future<void> _loadCompletedTasks() async {
    setState(() {
      _isLoading = true;
    });
    final loadedTasks = await DatabaseService.instance.getCompletedTasks();
    loadedTasks.sort((a, b) => b.completedAt!.compareTo(a.completedAt!));
    setState(() {
      _completedTasks = loadedTasks;
      _isLoading = false;
    });
  }

  void _deleteTask(String id) async {
    await DatabaseService.instance.deleteTask(id);
    _loadCompletedTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ukończone zadania'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _completedTasks.isEmpty
          ? const Center(
        child: Text(
          'Brak ukończonych zadań.',
          style: TextStyle(fontSize: 16),
        ),
      )
          : ListView.builder(
        itemCount: _completedTasks.length,
        itemBuilder: (context, index) {
          final task = _completedTasks[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            child: ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: Text(
                task.title,
                style: const TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: Colors.grey,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (task.description != null) Text(task.description!),
                  if (task.completedAt != null)
                    Text(
                      'Ukończono: ${DateFormat('dd-MM-yyyy HH:mm').format(task.completedAt!)}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                ],
              ),
              trailing: IconButton(
                icon: Icon(Icons.delete, color: Colors.red.withOpacity(0.7)),
                onPressed: () => _deleteTask(task.id),
              ),
            ),
          );
        },
      ),
    );
  }
}
