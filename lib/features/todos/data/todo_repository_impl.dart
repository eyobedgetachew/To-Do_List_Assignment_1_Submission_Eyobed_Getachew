import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/models.dart';
import '../../../domain/todo_repository.dart';

const _kPrefsKey = 'todo_app_todos_v1';

/// [TodoRepository] backed by [SharedPreferences] so data survives a reload,
/// with an in-memory cache for fast reads.
class TodoRepositoryImpl implements TodoRepository {
  TodoRepositoryImpl();

  final _todos = <Todo>[];
  bool _loaded = false;

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<void> _load() async {
    final prefs = await _prefs;
    final jsonList = prefs.getStringList(_kPrefsKey);
    _todos
      ..clear()
      ..addAll((jsonList ?? <String>[]).map((e) {
        final map = jsonDecode(e) as Map<String, dynamic>;
        return Todo(
          id: map['id'] as String,
          title: map['title'] as String,
          description: map['description'] as String? ?? '',
          isCompleted: map['isCompleted'] as bool? ?? false,
          createdAt: DateTime.parse(map['createdAt'] as String),
        );
      }));
    _loaded = true;
  }

  Future<void> _save() async {
    final prefs = await _prefs;
    await prefs.setStringList(
      _kPrefsKey,
      _todos
          .map((t) => jsonEncode({
                'id': t.id,
                'title': t.title,
                'description': t.description,
                'isCompleted': t.isCompleted,
                'createdAt': t.createdAt.toIso8601String(),
              }))
          .toList(),
    );
  }

  Future<void> _ensureLoaded() async {
    if (!_loaded) await _load();
  }

  /// Newest items first, so newly created items appear at the top of the list.
  @override
  Future<List<Todo>> all() async {
    await _ensureLoaded();
    final sorted = List<Todo>.from(_todos)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  @override
  Future<Todo> byId(String id) async {
    await _ensureLoaded();
    return _todos.firstWhere(
      (t) => t.id == id,
      orElse: () => throw StateError('No to-do with id $id'),
    );
  }

  @override
  Future<void> add(Todo todo) async {
    await _ensureLoaded();
    _todos.insert(0, todo);
    await _save();
  }

  @override
  Future<void> update(Todo todo) async {
    await _ensureLoaded();
    final index = _todos.indexWhere((t) => t.id == todo.id);
    if (index == -1) {
      throw StateError('No to-do with id ${todo.id}');
    }
    _todos[index] = todo;
    await _save();
  }

  @override
  Future<void> remove(String id) async {
    await _ensureLoaded();
    _todos.removeWhere((t) => t.id == id);
    await _save();
  }

  @override
  Future<void> toggle(String id) async {
    await _ensureLoaded();
    final index = _todos.indexWhere((t) => t.id == id);
    if (index == -1) {
      throw StateError('No to-do with id $id');
    }
    _todos[index] = _todos[index].copyWith(isCompleted: !_todos[index].isCompleted);
    await _save();
  }
}
