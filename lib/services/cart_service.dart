import 'dart:convert';
import 'package:http/http.dart' as http;

class CartService {
  static const String baseUrl = "https://dummyjson.com";

  static Future<List<dynamic>> getAllCarts() async {
    final res = await http.get(Uri.parse("$baseUrl/carts"));
    final data = jsonDecode(res.body);
    return data["carts"];
  }

  static Future<Map<String, dynamic>> getCart(int id) async {
    final res = await http.get(Uri.parse("$baseUrl/carts/$id"));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getUserCart(int userId) async {
    final res = await http.get(Uri.parse("$baseUrl/carts/user/$userId"));
    return jsonDecode(res.body);
  }

  // Add to cart (simulated)
  static Future<Map<String, dynamic>> addToCart({
    required int userId,
    required List<Map<String, int>> products,
  }) async {
    final res = await http.post(
      Uri.parse("$baseUrl/carts/add"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"userId": userId, "products": products}),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> deleteCart(int id) async {
    final res = await http.delete(Uri.parse("$baseUrl/carts/$id"));
    return jsonDecode(res.body);
  }
}