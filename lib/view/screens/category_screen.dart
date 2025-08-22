import 'package:flutter/material.dart';
import 'package:task_manager/models/category.dart';
import 'package:task_manager/utils/movable_category.dart';
import 'package:task_manager/view/widgets/category_widget.dart';
import 'package:task_manager/view/screens/category_form_screen.dart';
import 'package:uuid/uuid.dart';
import 'package:task_manager/services/database_service.dart';
import 'task_screen.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({Key? key}) : super(key: key);

  @override
  _CategoryScreenState createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  List<MovableCategory> _movableCategories = [];
  bool _isLoading = true;
  final Uuid uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
    });

    final List<Category> categories = await DatabaseService.instance.getAllCategories();

    if (categories.isEmpty) {
      final initialCategories = [
        Category(
          id: uuid.v4(),
          title: 'Pilne zadania domowe do zrobienia przed weekendem',
          priority: 1,
        ),
        Category(
          id: uuid.v4(),
          title: 'Projekty Flutter - Rozwój aplikacji',
          priority: 2,
        ),
        Category(
          id: uuid.v4(),
          title: 'Rzeczy do przeczytania',
          priority: 3,
        ),
        Category(
          id: uuid.v4(),
          title: 'Pomysły na wakacje',
          priority: 2,
        ),
      ];

      for (var category in initialCategories) {
        await DatabaseService.instance.insertCategory(category);
      }

      _loadCategories();
      return;
    }

    final List<MovableCategory> loadedMovableCategories = [];
    for (var category in categories) {
      final tasks = await DatabaseService.instance.getUncompletedTasksForCategory(category.id);
      loadedMovableCategories.add(
        MovableCategory(
          category: category,
          position: Offset(category.positionX ?? 50, category.positionY ?? 50),
          tasks: tasks,
        ),
      );
    }

    setState(() {
      _movableCategories = loadedMovableCategories;
      _isLoading = false;
    });
  }

  void _addCategory() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CategoryFormScreen()),
    );

    if (result != null && result is Category) {
      await DatabaseService.instance.insertCategory(result);
      _loadCategories();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kategoria "${result.title}" została dodana.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Moje Kategorie'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
        children: _movableCategories.map((movableCategory) {
          return Positioned(
            left: movableCategory.position.dx,
            top: movableCategory.position.dy,
            child: Draggable(
              data: movableCategory.category.id,
              feedback: Material(
                child: SizedBox(
                  width: 200,
                  child: CategoryWidget(
                    category: movableCategory.category,
                    onTap: () {},
                    onLongPress: () {},
                    tasks: movableCategory.tasks!,
                  ),
                ),
              ),
              child: SizedBox(
                width: 200,
                child: CategoryWidget(
                  category: movableCategory.category,
                  onTap: () async { // Zmiana na async
                    await Navigator.of(context).push( // Dodanie await
                      MaterialPageRoute(
                        builder: (_) => TaskScreen(category: movableCategory.category),
                      ),
                    );
                    _loadCategories(); // Odświeżenie danych po powrocie
                  },
                  onLongPress: () {
                    // ScaffoldMessenger.of(context).showSnackBar(
                    //   SnackBar(
                    //     content: Text('Długo przytrzymano: ${movableCategory.category.title}'),
                    //     //todo: gdy trzymamy, to pytanie o delete katefgorii i taskow w tej kat
                    //   ),
                    // );
                  },
                  tasks: movableCategory.tasks!,
                ),
              ),
              childWhenDragging: SizedBox(
                width: 200,
                child: Opacity(
                  opacity: 0.5,
                  child: CategoryWidget(
                    category: movableCategory.category,
                    onTap: () {},
                    onLongPress: () {},
                    tasks: movableCategory.tasks!,
                  ),
                ),
              ),
              onDragEnd: (details) {
                setState(() {
                  movableCategory.position = details.offset;
                });
                // Zapisz pozycję w bazie danych
                DatabaseService.instance.updateCategoryPosition(
                  movableCategory.category.id,
                  details.offset.dx,
                  details.offset.dy,
                );
                // ScaffoldMessenger.of(context).showSnackBar(
                //   SnackBar(
                //     content: Text('Kategoria "${movableCategory.category.title}" przeniesiona.'),
                //   ),
                // );
              },
            ),
          );
        }).toList(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCategory,
        child: const Icon(Icons.add),
      ),
    );
  }
}
