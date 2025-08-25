import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo_item.dart';
import '../utils/constants.dart';

class TodoService {
  static Future<List<TodoItem>> fetchTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final todosJson = prefs.getString(Constants.sharedPrefsTodosKey);
    if (todosJson == null) return [];
    final List<dynamic> list = jsonDecode(todosJson);
    return list.map((e) => TodoItem.fromJson(e)).toList();
  }

  static Future<void> addTodo(TodoItem todo) async {
    final todos = await fetchTodos();
    todos.add(todo);
    await _saveTodos(todos);
  }

  static Future<void> updateTodo(TodoItem updatedTodo) async {
    final todos = await fetchTodos();
    final index = todos.indexWhere((t) => t.todoId == updatedTodo.todoId);
    if (index != -1) {
      todos[index] = updatedTodo;
      await _saveTodos(todos);
    }
  }

  static Future<void> deleteTodo(int todoId) async {
    final todos = await fetchTodos();
    todos.removeWhere((t) => t.todoId == todoId);
    await _saveTodos(todos);
  }

  static Future<void> _saveTodos(List<TodoItem> todos) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(todos.map((e) => e.toJson()).toList());
    await prefs.setString(Constants.sharedPrefsTodosKey, jsonString);
  }


  static Future<int> generateTodoId() async {
    final prefs = await SharedPreferences.getInstance();
    int id = prefs.getInt('todo_id_counter') ?? 0;
    id++;
    await prefs.setInt('todo_id_counter', id);
    return id;
}
}