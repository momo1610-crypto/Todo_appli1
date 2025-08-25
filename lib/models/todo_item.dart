import 'package:equatable/equatable.dart';

class TodoItem extends Equatable {
  final int? todoId;
  final int? accountId;
  final String todo;
  final bool done;
  final DateTime date;

  const TodoItem({
    this.todoId,
    this.accountId,
    required this.todo,
    required this.done,
    required this.date,
  });

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      todoId: json['todo_id'] as int?,
      accountId: json['account_id'] as int?,
      todo: json['todo'] as String,
      done: (json['done'] is int) ? (json['done'] == 1) : json['done'] as bool,
      date: DateTime.parse(json['date'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'todo_id': todoId,
    'account_id': accountId,
    'todo': todo,
    'done': done ? 1 : 0, // pour MySQL BOOLEAN
    'date': date.toIso8601String(),
  };

  TodoItem copyWith({
    int? todoId,
    int? accountId,
    String? todo,
    bool? done,
    DateTime? date,
  }) {
    return TodoItem(
      todoId: todoId ?? this.todoId,
      accountId: accountId ?? this.accountId,
      todo: todo ?? this.todo,
      done: done ?? this.done,
      date: date ?? this.date,
    );
  }

  @override
  List<Object?> get props => [todoId, accountId, todo, done, date];
}
