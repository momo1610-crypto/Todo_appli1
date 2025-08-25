import 'dart:convert';
import 'package:todo_app/models/todo_item.dart';
import 'package:todo_app/utils/constants.dart';
import 'package:http/http.dart' as http;

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  Future<List<TodoItem>> fetchTodos(String accountId) async {
    final url = Uri.parse('${Constants.apiBaseUrl}/todos');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'account_id': accountId}),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body) as List<dynamic>;
      return jsonList
          .map((json) => TodoItem.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Échec de récupération des tâches');
    }
  }

  Future<bool> createTodo(TodoItem todo) async {
    final url = Uri.parse('${Constants.apiBaseUrl}/inserttodo');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'account_id': todo.accountId,
        'date': todo.date,
        'todo': todo.todo,
        'done': todo.done,
      }),
    );
    return response.statusCode == 201;
  }

  Future<bool> updateTodo(TodoItem todo) async {
    final url = Uri.parse('${Constants.apiBaseUrl}/updatetodo');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'todo_id': todo.todoId,
        'date': todo.date,
        'todo': todo.todo,
        'done': todo.done,
      }),
    );
    return response.statusCode == 200;
  }

  Future<bool> deleteTodo(int todoId) async {
    final url = Uri.parse('${Constants.apiBaseUrl}/deletetodo');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'todo_id': todoId}),
    );
    return response.statusCode == 200;
  }
}
