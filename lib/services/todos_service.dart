import 'dart:convert';
import 'package:http/http.dart' as http;

class TodosService {
  static const String baseUrl = "https://dummyjson.com";

  static Future<List<dynamic>> getAllTodos() async {
    final res = await http.get(Uri.parse("$baseUrl/todos"));
    final data = jsonDecode(res.body);
    return data["todos"];
  }

  static Future<List<dynamic>> getTodosByUser(int userId) async {
    final res = await http.get(Uri.parse("$baseUrl/todos/user/$userId"));
    final data = jsonDecode(res.body);
    return data["todos"];
  }

  static Future<Map<String, dynamic>> addTodo({
    required String todo,
    required int userId,
  }) async {
    final res = await http.post(
      Uri.parse("$baseUrl/todos/add"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"todo": todo, "completed": false, "userId": userId}),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> updateTodo(int id, bool completed) async {
    final res = await http.put(
      Uri.parse("$baseUrl/todos/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"completed": completed}),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> deleteTodo(int id) async {
    final res = await http.delete(Uri.parse("$baseUrl/todos/$id"));
    return jsonDecode(res.body);
  }
}