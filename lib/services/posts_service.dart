import 'dart:convert';
import 'package:http/http.dart' as http;

class PostsService {
  static const String baseUrl = "https://dummyjson.com";

  static Future<List<dynamic>> getAllPosts() async {
    final res = await http.get(Uri.parse("$baseUrl/posts"));
    final data = jsonDecode(res.body);
    return data["posts"];
  }

  static Future<Map<String, dynamic>> getPost(int id) async {
    final res = await http.get(Uri.parse("$baseUrl/posts/$id"));
    return jsonDecode(res.body);
  }

  static Future<List<dynamic>> searchPosts(String q) async {
    final res = await http.get(Uri.parse("$baseUrl/posts/search?q=$q"));
    final data = jsonDecode(res.body);
    return data["posts"];
  }

  static Future<List<dynamic>> getPostComments(int postId) async {
    final res = await http.get(Uri.parse("$baseUrl/posts/$postId/comments"));
    final data = jsonDecode(res.body);
    return data["comments"];
  }

  static Future<Map<String, dynamic>> addPost({
    required String title,
    required int userId,
  }) async {
    final res = await http.post(
      Uri.parse("$baseUrl/posts/add"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"title": title, "userId": userId}),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> deletePost(int id) async {
    final res = await http.delete(Uri.parse("$baseUrl/posts/$id"));
    return jsonDecode(res.body);
  }
}