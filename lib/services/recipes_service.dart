import 'dart:convert';
import 'package:http/http.dart' as http;

class RecipesService {
  static const String baseUrl = "https://dummyjson.com";

  static Future<List<dynamic>> getAllRecipes() async {
    final res = await http.get(Uri.parse("$baseUrl/recipes"));
    final data = jsonDecode(res.body);
    return data["recipes"];
  }

  static Future<Map<String, dynamic>> getRecipe(int id) async {
    final res = await http.get(Uri.parse("$baseUrl/recipes/$id"));
    return jsonDecode(res.body);
  }

  static Future<List<dynamic>> searchRecipes(String q) async {
    final res = await http.get(Uri.parse("$baseUrl/recipes/search?q=$q"));
    final data = jsonDecode(res.body);
    return data["recipes"];
  }

  static Future<List<dynamic>> getRecipesByTag(String tag) async {
    final res = await http.get(Uri.parse("$baseUrl/recipes/tag/$tag"));
    final data = jsonDecode(res.body);
    return data["recipes"];
  }
}