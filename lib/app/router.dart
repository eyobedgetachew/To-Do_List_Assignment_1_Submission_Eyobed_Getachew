import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/todos/presentation/todo_detail_screen.dart';
import '../features/todos/presentation/todo_form_screen.dart';
import '../features/todos/presentation/todo_list_screen.dart';

/// GoRouter configuration. Screens:
///   /          -> home (to-do list)
///   /add       -> create a new to-do item
///   /todos/:id -> details of a to-do item
///   /todos/:id/edit -> edit an existing to-do item
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const TodoListScreen(),
      ),
      GoRoute(
        path: '/add',
        builder: (context, state) => const TodoFormScreen(),
      ),
      GoRoute(
        path: '/todos/:id',
        builder: (context, state) =>
            TodoDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/todos/:id/edit',
        builder: (context, state) =>
            TodoFormScreen(id: state.pathParameters['id']!),
      ),
    ],
  );
});
