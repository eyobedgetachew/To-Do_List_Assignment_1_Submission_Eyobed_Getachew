import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/domain/models.dart';
import 'package:todo_app/features/todos/data/todo_repository_impl.dart';
import 'package:todo_app/features/todos/presentation/todo_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('TodoRepositoryImpl persists items in SharedPreferences', () async {
    final repo = TodoRepositoryImpl();

    await repo.add(Todo(
      id: 't1',
      title: 'Buy milk',
      description: '',
      isCompleted: false,
      createdAt: DateTime(2026, 12, 18),
    ));
    await repo.add(Todo(
      id: 't2',
      title: 'Write report',
      description: 'Q4 draft',
      isCompleted: true,
      createdAt: DateTime(2026, 12, 17),
    ));

    final all = await repo.all();
    expect(all, hasLength(2));
    // Newest first.
    expect(all.first.id, 't1');

    await repo.toggle('t2');
    expect((await repo.byId('t2')).isCompleted, isFalse);

    await repo.update(Todo(
      id: 't1',
      title: 'Buy oat milk',
      description: '',
      isCompleted: false,
      createdAt: DateTime(2026, 12, 18),
    ));
    expect((await repo.byId('t1')).title, 'Buy oat milk');

    await repo.remove('t2');
    expect((await repo.all()), hasLength(1));
  });

  test('todosProvider exposes items via Riverpod', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    final notifier = container.read(todosProvider.notifier);

    // Let the initial build complete before mutating state, otherwise the
    // completing build would overwrite the notifier's state.
    await container.read(todosProvider.future);

    await notifier.addTodo(Todo(
      id: 't1',
      title: 'Learn Riverpod',
      createdAt: DateTime(2026, 12, 18),
    ));

    final todos = container.read(todosProvider).value;
    expect(todos, hasLength(1));
    expect(todos!.first.title, 'Learn Riverpod');

    await notifier.toggle('t1');
    await container.read(todosProvider.future);
    expect(container.read(todosProvider).value!.first.isCompleted, isTrue);

    container.dispose();
  });
}
