import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/models/todo.dart';
import 'package:habit_forge/providers/storage_provider.dart';
import 'package:habit_forge/services/local_storage_service.dart';

final todoProvider = StateNotifierProvider<TodoNotifier, List<Todo>>((ref) {
  final storageService = ref.watch(localStorageServiceProvider);
  return TodoNotifier(storageService);
});

class TodoNotifier extends StateNotifier<List<Todo>> {
  final LocalStorageService _storageService;

  TodoNotifier(this._storageService) : super([]) {
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    final todos = await _storageService.getTodos();
    state = todos;
  }

  Future<void> addTodo(Todo todo) async {
    state = [...state, todo];
    await _storageService.saveTodos(state);
  }

  Future<void> toggleTodo(String id) async {
    state = state.map((todo) {
      if (todo.id == id) {
        return todo.copyWith(isCompleted: !todo.isCompleted);
      }
      return todo;
    }).toList();
    await _storageService.saveTodos(state);
  }

  Future<void> removeTodo(String id) async {
    state = state.where((t) => t.id != id).toList();
    await _storageService.saveTodos(state);
  }
}
