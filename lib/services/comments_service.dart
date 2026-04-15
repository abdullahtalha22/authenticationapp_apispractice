import 'dart:convert';
import 'package:http/http.dart' as http;

class CommentsService {
  static const String baseUrl = "https://dummyjson.com";

  static Future<List<dynamic>> getAllComments() async {
    final res = await http.get(Uri.parse("$baseUrl/comments"));
    final data = jsonDecode(res.body);
    return data["comments"];
  }

  static Future<List<dynamic>> getCommentsByPost(int postId) async {
    final res = await http.get(Uri.parse("$baseUrl/comments/post/$postId"));
    final data = jsonDecode(res.body);
    return data["comments"];
  }

  static Future<Map<String, dynamic>> addComment({
    required String body,
    required int postId,
    required int userId,
  }) async {
    final res = await http.post(
      Uri.parse("$baseUrl/comments/add"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"body": body, "postId": postId, "userId": userId}),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> deleteComment(int id) async {
    final res = await http.delete(Uri.parse("$baseUrl/comments/$id"));
    return jsonDecode(res.body);
  }
}