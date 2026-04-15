import 'dart:convert';
import 'package:http/http.dart' as http;

class UsersService {
  static const String baseUrl = "https://dummyjson.com";

  ///  GET ALL USERS
  static Future<List<dynamic>> getUsers() async {
    final res = await http.get(Uri.parse("$baseUrl/users"));

    final data = jsonDecode(res.body);
    return data["users"];
  }

  ///  GET SINGLE USER
  static Future<Map<String, dynamic>> getUser(int id) async {
    final res = await http.get(Uri.parse("$baseUrl/users/$id"));

    return jsonDecode(res.body);
  }

  ///  SEARCH USERS
  static Future<List<dynamic>> searchUsers(String query) async {
    final res = await http.get(
      Uri.parse("$baseUrl/users/search?q=$query"),
    );

    final data = jsonDecode(res.body);
    return data["users"];
  }

  ///  FILTER USERS
  static Future<List<dynamic>> filterUsers() async {
    final res = await http.get(
      Uri.parse("$baseUrl/users/filter?key=hair.color&value=Brown"),
    );

    final data = jsonDecode(res.body);
    return data["users"];
  }

  ///  PAGINATION
  static Future<List<dynamic>> getPaginatedUsers(int limit, int skip) async {
    final res = await http.get(
      Uri.parse("$baseUrl/users?limit=$limit&skip=$skip"),
    );

    final data = jsonDecode(res.body);
    return data["users"];
  }

  ///  ADD USER
  static Future<Map<String, dynamic>> addUser() async {
    final res = await http.post(
      Uri.parse("$baseUrl/users/add"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "firstName": "Abdullah",
        "lastName": "Talha",
        "age": 22,
      }),
    );

    return jsonDecode(res.body);
  }

  ///  UPDATE USER
  static Future<Map<String, dynamic>> updateUser(int id) async {
    final res = await http.put(
      Uri.parse("$baseUrl/users/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "lastName": "UpdatedName"
      }),
    );

    return jsonDecode(res.body);
  }

  ///  DELETE USER
  static Future<Map<String, dynamic>> deleteUser(int id) async {
    final res = await http.delete(
      Uri.parse("$baseUrl/users/$id"),
    );

    return jsonDecode(res.body);
  }

  /// USER POSTS
  static Future<List<dynamic>> getUserPosts(int id) async {
    final res = await http.get(
      Uri.parse("$baseUrl/users/$id/posts"),
    );

    final data = jsonDecode(res.body);
    return data["posts"];
  }

  ///  USER TODOS
  static Future<List<dynamic>> getUserTodos(int id) async {
    final res = await http.get(
      Uri.parse("$baseUrl/users/$id/todos"),
    );

    final data = jsonDecode(res.body);
    return data["todos"];
  }
}