import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models.dart';
import 'todo_providers.dart';

/// Create screen (/add) and edit screen (/todos/:id/edit).
/// Title is required; description is optional.
class TodoFormScreen extends ConsumerStatefulWidget {
  const TodoFormScreen({super.key, this.id});

  final String? id;

  @override
  ConsumerState<TodoFormScreen> createState() => _TodoFormScreenState();
}

class _TodoFormScreenState extends ConsumerState<TodoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.id != null;
    final editing = isEditing
        ? (() {
            final found = ref
                .watch(todosProvider)
                .value
                ?.indexWhere((t) => t.id == widget.id);
            return found == null || found == -1
                ? null
                : ref.read(todosProvider).value![found];
          }())
        : null;
    if (editing != null && _titleController.text.isEmpty) {
      _titleController.text = editing.title;
      _descriptionController.text = editing.description;
    }

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit To-Do' : 'Add To-Do')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title *',
                  hintText: 'What needs to be done?',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'Additional details',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _save(context, editing),
                      child: Text(isEditing ? 'Save changes' : 'Create'),
                    ),
                  ),
                  if (isEditing) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save(BuildContext context, Todo? editing) {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final todo = Todo(
      id: editing?.id ?? now.toIso8601String(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      isCompleted: editing?.isCompleted ?? false,
      createdAt: editing?.createdAt ?? now,
    );
    if (editing == null) {
      ref.read(todosProvider.notifier).addTodo(todo);
    } else {
      ref.read(todosProvider.notifier).updateTodo(todo);
    }
    context.pop();
  }
}
