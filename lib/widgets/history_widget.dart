import 'package:flutter/material.dart';
import '../models/todo_item.dart';
import '../widgets/todo_tile.dart';

class HistoryWidget extends StatelessWidget {
  final List<TodoItem> todos;
  final Function(int) onDelete;
  final Function(TodoItem) onToggleCompleted;
  final Function(TodoItem) onEdit;

  const HistoryWidget({
    super.key,
    required this.todos,
    required this.onDelete,
    required this.onToggleCompleted,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 16),
        Text(
          'Historique des tâches accomplies',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (todos.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Aucune tâche accomplie. Félicitations à venir !',
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          ...todos.map((todo) => TodoTile(
            todo: todo,
            onToggleCompleted: () => onToggleCompleted(todo),
            onDelete: () => onDelete(todo.todoId!),
            onEdit: () => onEdit(todo),
          )),
      ],
    );
  }
}