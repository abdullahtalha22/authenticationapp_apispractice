import 'dart:convert';
import 'package:http/http.dart' as http;

class QuotesService {
  static const String baseUrl = "https://dummyjson.com";

  static Future<List<dynamic>> getAllQuotes() async {
    final res = await http.get(Uri.parse("$baseUrl/quotes"));
    final data = jsonDecode(res.body);
    return data["quotes"];
  }

  static Future<Map<String, dynamic>> getRandomQuote() async {
    final res = await http.get(Uri.parse("$baseUrl/quotes/random"));
    return jsonDecode(res.body);
  }
}