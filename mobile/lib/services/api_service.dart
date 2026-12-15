
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  // Chrome par local testing ke liye
  static const String baseUrl = 'http://localhost:5000';

  static const storage = FlutterSecureStorage();

  // REGISTER
  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return data;
    }

    throw Exception(data['message'] ?? 'Registration failed');
  }

  // LOGIN
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      await storage.write(
        key: 'token',
        value: data['token'],
      );

      return data;
    }

    throw Exception(data['message'] ?? 'Login failed');
  }

  // GET TODOS
  static Future<List<dynamic>> getTodos() async {
    final token = await storage.read(key: 'token');

    final response = await http.get(
      Uri.parse('$baseUrl/todos'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data['todos'];
    }

    throw Exception(data['message'] ?? 'Failed to load todos');
  }

  // CREATE TODO
  static Future<Map<String, dynamic>> createTodo(
    Map<String, dynamic> todo,
  ) async {
    final token = await storage.read(key: 'token');

    final response = await http.post(
      Uri.parse('$baseUrl/todos'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(todo),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return data;
    }

    throw Exception(data['message'] ?? 'Todo creation failed');
  }

  // UPDATE TODO
  static Future<Map<String, dynamic>> updateTodo(
    String id,
    Map<String, dynamic> todo,
  ) async {
    final token = await storage.read(key: 'token');

    final response = await http.put(
      Uri.parse('$baseUrl/todos/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(todo),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    }

    throw Exception(data['message'] ?? 'Todo update failed');
  }

  // DELETE TODO
  static Future<void> deleteTodo(String id) async {
    final token = await storage.read(key: 'token');

    final response = await http.delete(
      Uri.parse('$baseUrl/todos/$id'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Todo deletion failed');
    }
  }

  // LOGOUT
  static Future<void> logout() async {
    await storage.delete(key: 'token');
  }
}
