
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TodoProvider extends ChangeNotifier {
  List<dynamic> todos = [];

  bool isLoading = false;
  String errorMessage = '';

  Future<void> loadTodos() async {
    isLoading = true;
    errorMessage = '';
    notifyListeners();

    try {
      todos = await ApiService.getTodos();
    } catch (error) {
      errorMessage = error.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> addTodo(Map<String, dynamic> todo) async {
    await ApiService.createTodo(todo);
    await loadTodos();
  }

  Future<void> updateTodo(String id, Map<String, dynamic> todo) async {
    await ApiService.updateTodo(id, todo);
    await loadTodos();
  }

  Future<void> deleteTodo(String id) async {
    await ApiService.deleteTodo(id);
    await loadTodos();
  }
}
