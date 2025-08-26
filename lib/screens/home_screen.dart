import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../services/todo_service.dart';
import '../models/user.dart';
import '../models/todo_item.dart';
import '../widgets/profile_widget.dart';
import '../widgets/weather_widget.dart';
import '../widgets/todo_tile.dart';
import '../widgets/search_widget.dart';
import '../widgets/history_widget.dart';
import '../utils/helpers.dart';
import 'dart:io';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  User? _user;
  List<TodoItem> _todos = [];
  bool _isLoading = true;
  String _searchQuery = '';
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = await ProfileService.getProfile();
    final todos = await TodoService.fetchTodos();
    setState(() {
      _user = user;
      _todos = todos;
      _isLoading = false;
    });
  }

  List<TodoItem> _getCompletedTodos() {
    return _todos.where((todo) => todo.done).toList();
  }

  List<TodoItem> _getActiveTodos() {
    return _todos.where((todo) => !todo.done).toList();
  }

  Future<void> _addTodoDialog() async {
    final todoController = TextEditingController();
    DateTime? dueDate;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Ajouter une tâche'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: todoController,
                  decoration: const InputDecoration(labelText: 'Tâche'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(dueDate == null
                        ? 'Date limite non sélectionnée'
                        : 'Date limite : ${formatDate(dueDate!)}'),
                    const Spacer(),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: dueDate ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                        );
                        if (picked != null) setStateDialog(() => dueDate = picked);
                      },
                      child: const Text('Sélectionner date'),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(context).pop(), child: const Text('Annuler')),
              ElevatedButton(
                  onPressed: () async {
                    if (todoController.text.trim().isEmpty) {
                      showSnackBar(context, 'Le contenu de la tâche est obligatoire');
                      return;
                    }
                    if (dueDate == null) {
                      showSnackBar(context, 'Veuillez sélectionner une date limite');
                      return;
                    }

                    final id = await TodoService.generateTodoId();
                    final newTodo = TodoItem(
                        todoId: id,
                        accountId: _user!.id,
                        todo: todoController.text.trim(),
                        done: false,
                        date: dueDate!);
                    await TodoService.addTodo(newTodo);
                    await _loadData();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Ajouter')),
            ],
          );
        });
      },
    );
  }

  Future<void> _editTodoDialog(TodoItem todo) async {
    final todoController = TextEditingController(text: todo.todo);
    DateTime? dueDate = todo.date;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Modifier la tâche'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: todoController,
                  decoration: const InputDecoration(labelText: 'Tâche'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(dueDate == null
                        ? 'Date limite non sélectionnée'
                        : 'Date limite : ${formatDate(dueDate!)}'),
                    const Spacer(),
                    TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                              context: context,
                              initialDate: dueDate ?? DateTime.now(),
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 365 * 5)));
                          if (picked != null) setStateDialog(() => dueDate = picked);
                        },
                        child: const Text('Sélectionner date')),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(context).pop(), child: const Text('Annuler')),
              ElevatedButton(
                  onPressed: () async {
                    if (todoController.text.trim().isEmpty) {
                      showSnackBar(context, 'Le contenu de la tâche est obligatoire');
                      return;
                    }
                    if (dueDate == null) {
                      showSnackBar(context, 'Veuillez sélectionner une date limite');
                      return;
                    }
                    final updatedTodo =
                    todo.copyWith(todo: todoController.text.trim(), date: dueDate);
                    await TodoService.updateTodo(updatedTodo);
                    await _loadData();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Enregistrer')),
            ],
          );
        });
      },
    );
  }

  Future<void> _toggleCompleted(TodoItem todo) async {
    final updated = todo.copyWith(done: !todo.done);
    await TodoService.updateTodo(updated);
    await _loadData();
  }

  Future<void> _deleteTodo(int todoId) async {
    await TodoService.deleteTodo(todoId);
    await _loadData();
  }

  Future<void> _editProfileDialog() async {
    if (_user == null) return;

    final usernameController = TextEditingController(text: _user!.username);
    final emailController = TextEditingController(text: _user!.email);
    File? profileImageFile;
    String profileImageUrl = _user!.profileImageUrl;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Modifier le profil'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: usernameController, decoration: const InputDecoration(labelText: 'Nom d\'utilisateur')),
                TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email'), keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 12),
                CircleAvatar(
                  radius: 36,
                  backgroundImage: _user!.profileImageUrl.startsWith('http')
                      ? NetworkImage(_user!.profileImageUrl)
                      : FileImage(File(_user!.profileImageUrl)) as ImageProvider,
                ),

                TextButton(
                    onPressed: () async {
                      final picker = ImagePicker();
                      final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                      if (pickedFile != null) setStateDialog(() => profileImageFile = File(pickedFile.path));
                    },
                    child: const Text('Choisir depuis la galerie')),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Annuler')),
              ElevatedButton(
                  onPressed: () async {
                    final username = usernameController.text.trim();
                    final email = emailController.text.trim();
                    if (username.isEmpty) {
                      showSnackBar(context, 'Le nom d\'utilisateur est obligatoire');
                      return;
                    }
                    if (!validateEmail(email)) {
                      showSnackBar(context, 'Email invalide');
                      return;
                    }
                    String imageUrl = profileImageUrl;
                    if (profileImageFile != null) imageUrl = profileImageFile!.path;
                    final updatedUser = _user!.copyWith(username: username, email: email, profileImageUrl: imageUrl);
                    await ProfileService.updateProfile(updatedUser);
                    setState(() => _user = updatedUser);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Enregistrer')),
            ],
          );
        });
      },
    );
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accueil')),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Theme.of(context).primaryColor),
              child: _user == null
                  ? const SizedBox.shrink()
                  : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundImage: _user!.profileImageUrl.startsWith('http')
                        ? NetworkImage(_user!.profileImageUrl)
                        : FileImage(File(_user!.profileImageUrl)) as ImageProvider,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _user!.username,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  Text(
                    _user!.email,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            ListTile(leading: const Icon(Icons.logout), title: const Text('Déconnexion'), onTap: () {
              Navigator.of(context).pop();
              _logout();
            }),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_user != null) ProfileWidget(user: _user!, onEdit: _editProfileDialog),
            const SizedBox(height: 16),
            const WeatherWidget(),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedTabIndex == 0
                          ? Theme.of(context).primaryColor
                          : Colors.grey[300],
                      foregroundColor: _selectedTabIndex == 0
                          ? Colors.white
                          : Colors.black,
                    ),
                    onPressed: () => setState(() => _selectedTabIndex = 0),
                    child: const Text('Recherche'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedTabIndex == 1
                          ? Theme.of(context).primaryColor
                          : Colors.grey[300],
                      foregroundColor: _selectedTabIndex == 1
                          ? Colors.white
                          : Colors.black,
                    ),
                    onPressed: () => setState(() => _selectedTabIndex = 1),
                    child: const Text('Historique'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_selectedTabIndex == 0)
              SearchWidget(
                searchQuery: _searchQuery,
                onSearchChanged: (value) => setState(() => _searchQuery = value),
                todos: _getActiveTodos(),
                onToggleCompleted: _toggleCompleted,
                onDelete: _deleteTodo,
                onEdit: _editTodoDialog,
              )
            else
              HistoryWidget(
                todos: _getCompletedTodos(),
                onDelete: _deleteTodo,
                onToggleCompleted: _toggleCompleted,
                onEdit: _editTodoDialog,
              ),
          ],
        ),
      ),
      floatingActionButton: _selectedTabIndex == 0
          ? FloatingActionButton(
        onPressed: _addTodoDialog,
        child: const Icon(Icons.add),
      )
          : null,
    );
  }
}