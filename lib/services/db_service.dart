import 'dart:async';
import 'package:todo_app/models/todo_item.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DbService {
  DbService._privateConstructor();
  static final DbService instance = DbService._privateConstructor();
  static Database? _database;

  Future<Database> get database async => _database ??= await _initDb();

  Future<Database> _initDb() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'todos.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  FutureOr<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE todo_tables(
        todo_id INTEGER PRIMARY KEY AUTOINCREMENT,
        todo TEXT NOT NULL,
        date TEXT NOT NULL,
        done INTEGER NOT NULL,
        account_id TEXT NOT NULL
      )
    ''');
  }

  Future<List<TodoItem>> getTodos(String accountId) async {
    final db = await database;
    final maps = await db.query(
      'todo_tables',
      where: 'account_id = ?',
      whereArgs: [accountId],
      orderBy: 'date ASC',
    );

    return List.generate(maps.length, (i) => TodoItem.fromJson(maps[i]));
  }

  Future<void> insertTodo(TodoItem todo) async {
    final db = await database;
    await db.insert(
      'todo_tables',
      todo.toJson()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateTodo(TodoItem todo) async {
    if (todo.todoId == null) return;
    final db = await database;
    await db.update(
      'todo_tables',
      todo.toJson(),
      where: 'todo_id = ? AND account_id = ?',
      whereArgs: [todo.todoId, todo.accountId],
    );
  }



  Future<void> deleteTodo(int id, String accountId) async {
    final db = await database;
    await db.delete(
      'todo_tables',
      where: 'todo_id = ? AND account_id = ?',
      whereArgs: [id, accountId],
    );
  }

  Future<void> clearTodos(String accountId) async {
    final db = await database;
    await db.delete(
      'todo_tables',
      where: 'account_id = ?',
      whereArgs: [accountId],
    );
  }
}
