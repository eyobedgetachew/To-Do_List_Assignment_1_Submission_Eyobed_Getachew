# To-Do List App — Assignment 1

Flutter To-Do List application built for **Assignment 1: To-Do List App**.

## How it maps to the assignment

| Requirement | Where |
|---|---|
| Flutter app | `pubspec.yaml`, `lib/main.dart` |
| go_router navigation | `lib/app/router.dart` |
| Riverpod state management | `lib/features/todos/presentation/todo_providers.dart` |
| Folder structure (app / domain / feature) | `lib/app`, `lib/domain`, `lib/features/todos` |
| Home screen shows all items, first on launch | `lib/features/todos/presentation/todo_list_screen.dart` |
| Add item: title required, description optional | `todo_form_screen.dart` |
| New items at top of the list | `todo_repository_impl.dart` (all() sorts newest first) |
| Mark completed; crossed-out title | `TodoTile`, `TodoDetailScreen` (TextDecoration.lineThrough) |
| Tap → details screen with title + full description | `todo_detail_screen.dart` |
| Edit existing items (optional) | `/todos/:id/edit` route + `TodoFormScreen` |
| Data survives a reload via shared_preferences (optional) | `TodoRepositoryImpl` |

## Run

```sh
flutter pub get
flutter run        # or: flutter build web / flutter build apk
```

Tests:

```sh
flutter test
```

## Submission

1. Push this project's source to a **public** GitHub repository.
2. Make sure the `build/` folder is **not** included (see `.gitignore`).
3. Email the repository link with subject:

   `To-Do List Assignment 1 Submission + Your Full Name`

Deadline: Friday, December 18.
