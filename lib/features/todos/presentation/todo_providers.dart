import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models.dart';
import '../../../domain/todo_repository.dart';
import '../data/todo_repository_impl.dart';

final todoRepositoryProvider = Provider<TodoRepository>((ref) {
  return TodoRepositoryImpl();
});

final todosProvider = AsyncNotifierProvider<TodosNotifier, List<Todo>>(
  TodosNotifier.new,
);

class TodosNotifier extends AsyncNotifier<List<Todo>> {
  @override
  Future<List<Todo>> build() async {
    return ref.read(todoRepositoryProvider).all();
  }

  Future<void> addTodo(Todo todo) async {
    await ref.read(todoRepositoryProvider).add(todo);
    state = await AsyncValue.guard(() => ref.read(todoRepositoryProvider).all());
  }

  Future<void> updateTodo(Todo todo) async {
    await ref.read(todoRepositoryProvider).update(todo);
    state = await AsyncValue.guard(() => ref.read(todoRepositoryProvider).all());
  }

  Future<void> remove(String id) async {
    await ref.read(todoRepositoryProvider).remove(id);
    state = await AsyncValue.guard(() => ref.read(todoRepositoryProvider).all());
  }

  Future<void> toggle(String id) async {
    await ref.read(todoRepositoryProvider).toggle(id);
    state = await AsyncValue.guard(() => ref.read(todoRepositoryProvider).all());
  }
}
