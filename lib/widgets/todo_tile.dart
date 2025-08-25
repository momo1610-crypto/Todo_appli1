import 'package:flutter/material.dart';
import '../models/todo_item.dart';
import '../utils/helpers.dart';

class TodoTile extends StatelessWidget {
  final TodoItem todo;
  final VoidCallback onToggleCompleted;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TodoTile({
    super.key,
    required this.todo,
    required this.onToggleCompleted,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final dueDateText = formatDate(todo.date);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Checkbox(
          value: todo.done,
          onChanged: (_) => onToggleCompleted(),
        ),
        title: Text(
          todo.todo,
          style: TextStyle(
            decoration: todo.done ? TextDecoration.lineThrough : TextDecoration.none,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          'Date limite : $dueDateText',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blueAccent),
              onPressed: onEdit,
              tooltip: 'Modifier la tâche',
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: onDelete,
              tooltip: 'Supprimer la tâche',
            ),
          ],
        ),
      ),
    );
  }
}
