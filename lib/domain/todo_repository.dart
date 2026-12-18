import 'models.dart';

/// Abstract interface for persisting and fetching to-do items.
abstract interface class TodoRepository {
  /// All to-do items (callers are responsible for ordering).
  Future<List<Todo>> all();

  /// A single to-do item by id; throws [StateError] when missing.
  Future<Todo> byId(String id);

  Future<void> add(Todo todo);
  Future<void> update(Todo todo);
  Future<void> remove(String id);
  Future<void> toggle(String id);
}
