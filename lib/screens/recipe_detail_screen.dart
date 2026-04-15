import 'package:flutter/material.dart';
import '../services/recipes_service.dart';

// This screen receives a recipe ID from the recipes list screen
// and fetches the full recipe details from the API
class RecipeDetailScreen extends StatefulWidget {
  final int recipeId;
  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  Map<String, dynamic>? recipe; // stores the full recipe data from API
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadRecipe(); // called automatically when screen opens
  }

  // This calls: GET https://dummyjson.com/recipes/{id}
  // Returns all recipe fields: name, ingredients, instructions, etc.
  Future<void> loadRecipe() async {
    final data = await RecipesService.getRecipe(widget.recipeId);
    if (!mounted) return; // safety check: don't update if screen was closed
    setState(() {
      recipe = data;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : recipe == null
          ? const Center(child: Text("Recipe not found"))
          : CustomScrollView(
        slivers: [
          // SliverAppBar: the image at top collapses as you scroll
          SliverAppBar(
            expandedHeight: 260,
            pinned: true, // keeps the back button visible while scrolling
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                recipe!["image"] ?? "",
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.restaurant, size: 80, color: Colors.grey),
                ),
              ),
            ),
          ),

          // All content below the image
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Recipe Name
                  Text(
                    recipe!["name"] ?? "",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Stats Row: cook time, servings, rating
                  _buildStatsRow(),

                  const SizedBox(height: 12),

                  // Meal type + difficulty chips
                  _buildChipsRow(),

                  const SizedBox(height: 20),

                  // Tags section
                  _buildTagsSection(),

                  const SizedBox(height: 20),

                  // Cuisine & Calorie info
                  _buildInfoCards(),

                  const SizedBox(height: 24),

                  // Ingredients list
                  _buildSectionTitle("Ingredients"),
                  const SizedBox(height: 10),
                  _buildIngredients(),

                  const SizedBox(height: 24),

                  // Step-by-step instructions
                  _buildSectionTitle("Instructions"),
                  const SizedBox(height: 10),
                  _buildInstructions(),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Stats row: cook time, prep time, servings, rating
  Widget _buildStatsRow() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(Icons.timer, "${recipe!["cookTimeMinutes"]} min", "Cook"),
          _divider(),
          _statItem(Icons.hourglass_top, "${recipe!["prepTimeMinutes"]} min", "Prep"),
          _divider(),
          _statItem(Icons.people, "${recipe!["servings"]}", "Servings"),
          _divider(),
          _statItem(Icons.star, "${recipe!["rating"]}", "Rating",
              color: Colors.amber),
        ],
      ),
    );
  }

  // A single stat item inside the stats row
  Widget _statItem(IconData icon, String value, String label,
      {Color color = Colors.blue}) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
      ],
    );
  }

  Widget _divider() =>
      Container(height: 40, width: 1, color: Colors.grey.shade200);

  // Meal type and difficulty shown as colored chips
  Widget _buildChipsRow() {
    return Wrap(
      spacing: 8,
      children: [
        if (recipe!["mealType"] != null)
          ...(recipe!["mealType"] as List).map((m) => Chip(
            label: Text(m.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 12)),
            backgroundColor: Colors.orange,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          )),
        if (recipe!["difficulty"] != null)
          Chip(
            label: Text(recipe!["difficulty"],
                style: const TextStyle(color: Colors.white, fontSize: 12)),
            backgroundColor: _difficultyColor(recipe!["difficulty"]),
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
      ],
    );
  }

  // Color changes based on difficulty level
  Color _difficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case "easy":
        return Colors.green;
      case "medium":
        return Colors.orange;
      case "hard":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Tags displayed as small chips
  Widget _buildTagsSection() {
    final tags = recipe!["tags"] as List? ?? [];
    if (tags.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Tags"),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: tags
              .map((t) => Chip(
            label: Text("#$t",
                style: const TextStyle(
                    fontSize: 11, color: Colors.deepOrange)),
            backgroundColor: Colors.orange.shade50,
            padding: EdgeInsets.zero,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ))
              .toList(),
        ),
      ],
    );
  }

  // Cuisine type and calorie count in info cards
  Widget _buildInfoCards() {
    return Row(
      children: [
        Expanded(
          child: _infoCard(
            Icons.public,
            "Cuisine",
            recipe!["cuisine"] ?? "Unknown",
            Colors.blue,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _infoCard(
            Icons.local_fire_department,
            "Calories",
            "${recipe!["caloriesPerServing"] ?? "?"} kcal",
            Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _infoCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(color: color, fontSize: 11)),
              Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }

  // Ingredients — each item shown with a bullet and checkmark style
  Widget _buildIngredients() {
    final ingredients = recipe!["ingredients"] as List? ?? [];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: ingredients.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          return ListTile(
            dense: true,
            leading: CircleAvatar(
              radius: 12,
              backgroundColor: Colors.green.shade50,
              child:
              const Icon(Icons.check, size: 14, color: Colors.green),
            ),
            title: Text(ingredients[i].toString(),
                style: const TextStyle(fontSize: 14)),
          );
        },
      ),
    );
  }

  // Instructions — each step numbered
  Widget _buildInstructions() {
    final instructions = recipe!["instructions"] as List? ?? [];
    return Column(
      children: instructions.asMap().entries.map((entry) {
        final stepNumber = entry.key + 1; // starts from 1
        final stepText = entry.value.toString();
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04), blurRadius: 6),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step number badge
              CircleAvatar(
                radius: 16,
                backgroundColor: Colors.deepOrange,
                child: Text(
                  "$stepNumber",
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(stepText,
                    style: const TextStyle(fontSize: 14, height: 1.5)),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // Reusable bold section title
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }
}