import 'package:flutter/material.dart';
import '../services/recipes_service.dart';
import 'recipe_detail_screen.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  List recipes = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadRecipes();
  }

  Future<void> loadRecipes() async {
    recipes = await RecipesService.getAllRecipes();
    if (!mounted) return;
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Recipes"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: recipes.length,
        itemBuilder: (context, i) {
          final r = recipes[i];
          // GestureDetector wraps the card — tapping anywhere on it navigates
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                // Pass the recipe ID to the detail screen
                builder: (_) =>
                    RecipeDetailScreen(recipeId: r["id"]),
              ),
            ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14),
                    ),
                    child: Image.network(
                      r["image"] ?? "",
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 160,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.restaurant,
                            size: 60, color: Colors.grey),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r["name"] ?? "",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.timer,
                                size: 14, color: Colors.grey),
                            Text(" ${r["cookTimeMinutes"]} min  "),
                            const Icon(Icons.people,
                                size: 14, color: Colors.grey),
                            Text(" ${r["servings"]} servings  "),
                            const Icon(Icons.star,
                                size: 14, color: Colors.amber),
                            Text(" ${r["rating"]}"),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Small arrow hint so user knows it's tappable
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text("View Recipe",
                                style: TextStyle(
                                    color: Colors.deepOrange,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                            const Icon(Icons.arrow_forward_ios,
                                size: 12, color: Colors.deepOrange),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}