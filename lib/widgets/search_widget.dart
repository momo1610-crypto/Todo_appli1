import 'package:flutter/material.dart';
import 'package:todo_app/widgets/todo_tile.dart';

import '../models/todo_item.dart';

class SearchWidget extends StatelessWidget {
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final List<TodoItem> todos;
  final Function(TodoItem) onToggleCompleted;
  final Function(int) onDelete;
  final Function(TodoItem) onEdit;

  const SearchWidget({
    super.key,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.todos,
    required this.onToggleCompleted,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final filteredTodos = searchQuery.isEmpty
        ? todos
        : todos
        .where((todo) =>
        todo.todo.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    return Column(
      children: [
        TextField(
          decoration: InputDecoration(
            labelText: 'Rechercher une tâche',
            prefixIcon: const Icon(Icons.search),
            border: const OutlineInputBorder(),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () => onSearchChanged(''),
            )
                : null,
          ),
          onChanged: onSearchChanged,
        ),
        const SizedBox(height: 16),
        if (filteredTodos.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Aucune tâche trouvée avec cette recherche',
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          ...filteredTodos.map((todo) => TodoTile(
            todo: todo,
            onToggleCompleted: () => onToggleCompleted(todo),
            onDelete: () => onDelete(todo.todoId!),
            onEdit: () => onEdit(todo),
          )),
      ],
    );
  }
}