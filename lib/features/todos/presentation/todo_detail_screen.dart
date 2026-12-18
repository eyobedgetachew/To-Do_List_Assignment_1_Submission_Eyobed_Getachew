import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../domain/models.dart';
import 'todo_providers.dart';

/// Details screen for a to-do item: title and full description, plus
/// completion toggle, edit and delete actions.
class TodoDetailScreen extends ConsumerWidget {
  const TodoDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('To-Do Details')),
      body: ref.watch(todosProvider).when(
        data: (todos) {
          final found = todos.indexWhere((t) => t.id == id);
          final todo = found == -1 ? null : todos[found];
          if (todo == null) {
            return const Center(child: Text('To-do item not found.'));
          }
          return _buildBody(context, ref, todo);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, Todo todo) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Checkbox(
                value: todo.isCompleted,
                onChanged: (_) =>
                    ref.read(todosProvider.notifier).toggle(todo.id),
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: Text(
                  todo.title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        decoration: todo.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.l),
          Text(
            'Description',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            todo.description.isEmpty ? '(no description)' : todo.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.l),
          Text(
            'Created ${_format(todo.createdAt)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.l),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonal(
                  onPressed: () => context.push('/todos/${todo.id}/edit'),
                  child: const Text('Edit'),
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: TextButton(
                  onPressed: () => _confirmDelete(context, ref, todo),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  child: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _format(DateTime time) =>
      '${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')}';

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Todo todo) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete to-do?'),
        content: Text('Delete "${todo.title}"?'),
        actions: [
          TextButton(onPressed: () => context.pop(false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => context.pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await ref.read(todosProvider.notifier).remove(todo.id);
      if (context.mounted) context.pop();
    }
  }
}
