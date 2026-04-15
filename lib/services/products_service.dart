import 'dart:convert';
import 'package:http/http.dart' as http;

class ProductsService {
  static const String baseUrl = "https://dummyjson.com";

  static Future<List<dynamic>> getAllProducts() async {
    final res = await http.get(Uri.parse("$baseUrl/products"));
    final data = jsonDecode(res.body);
    return data["products"];
  }

  static Future<Map<String, dynamic>> getProduct(int id) async {
    final res = await http.get(Uri.parse("$baseUrl/products/$id"));
    return jsonDecode(res.body);
  }

  static Future<List<dynamic>> searchProducts(String q) async {
    final res = await http.get(Uri.parse("$baseUrl/products/search?q=$q"));
    final data = jsonDecode(res.body);
    return data["products"];
  }

  static Future<List<dynamic>> getCategories() async {
    final res = await http.get(Uri.parse("$baseUrl/products/category-list"));
    return jsonDecode(res.body);
  }

  static Future<List<dynamic>> getByCategory(String category) async {
    final res = await http.get(Uri.parse("$baseUrl/products/category/$category"));
    final data = jsonDecode(res.body);
    return data["products"];
  }

  static Future<Map<String, dynamic>> addProduct(String title) async {
    final res = await http.post(
      Uri.parse("$baseUrl/products/add"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"title": title}),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> updateProduct(int id, String title) async {
    final res = await http.put(
      Uri.parse("$baseUrl/products/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"title": title}),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> deleteProduct(int id) async {
    final res = await http.delete(Uri.parse("$baseUrl/products/$id"));
    return jsonDecode(res.body);
  }
}