import 'package:flutter/material.dart';
import 'package:task_manager/models/category.dart';
import 'package:uuid/uuid.dart';

class CategoryFormScreen extends StatefulWidget {
  const CategoryFormScreen({Key? key}) : super(key: key);

  @override
  _CategoryFormScreenState createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  int _priority = 1;
  final Uuid uuid = const Uuid();

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final newCategory = Category(
        id: uuid.v4(),
        title: _titleController.text,
        priority: _priority,
      );
      Navigator.of(context).pop(newCategory);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dodaj nową kategorię'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Nazwa kategorii',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Wprowadź nazwę kategorii';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<int>(
                value: _priority,
                decoration: const InputDecoration(
                  labelText: 'Priorytet',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Pilne (Niebieski)')),
                  DropdownMenuItem(value: 2, child: Text('Ważne (Żółty)')),
                  DropdownMenuItem(value: 3, child: Text('Krytyczne (Czerwony)')),
                  DropdownMenuItem(value: 0, child: Text('Standardowy (Zielony)')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _priority = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                child: const Text('Dodaj kategorię'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
