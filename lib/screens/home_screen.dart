import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../services/cart_manager.dart';
import 'login_screen.dart';
import 'users_screen.dart';
import 'image_screen.dart';
import 'products_screen.dart';
import 'cart_screen.dart';
import 'todos_screen.dart';
import 'posts_screen.dart';
import 'quotes_screen.dart';
import 'recipes_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? userData;
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    try {
      final String? token = await StorageService.getToken();
      if (token == null) {
        setState(() {
          isLoading = false;
          error = "No token found";
        });
        return;
      }
      final result = await AuthService.getUser(token);
      if (!mounted) return;
      if (result["success"] == true) {
        setState(() {
          userData = result["data"];
          isLoading = false;
        });
      } else {
        setState(() {
          error = result["message"] ?? "Failed to load user";
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = "Error: $e";
        isLoading = false;
      });
    }
  }

  Future<void> logout() async {
    await StorageService.deleteToken();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  void navigate(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    ).then((_) => setState(() {})); // refresh cart count on return
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text("Dashboard", style: TextStyle(color: Colors.black)),
        actions: [
          // Cart Icon with badge
          IconButton(
            onPressed: () => navigate(const CartScreen()),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_cart, color: Colors.black),
                if (CartManager.count > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: CircleAvatar(
                      radius: 9,
                      backgroundColor: Colors.red,
                      child: Text(
                        "${CartManager.count}",
                        style: const TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout, color: Colors.red),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
        child: Text(error!, style: const TextStyle(color: Colors.red)),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileCard(),

            const SizedBox(height: 24),

            const Text(
              "API Modules",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.0,
              ),
              children: [
                _buildCard("Products", Icons.shopping_bag, Colors.blue,
                        () => navigate(const ProductsScreen())),
                _buildCard("Users", Icons.people, Colors.purple,
                        () => navigate(const UsersScreen())),
                _buildCard("Images", Icons.image, Colors.green,
                        () => navigate(const ImageScreen())),
                _buildCard("Posts", Icons.article, Colors.orange,
                        () => navigate(const PostsScreen())),
                _buildCard("Todos", Icons.check_circle, Colors.teal,
                        () => navigate(const TodosScreen())),
                _buildCard("Quotes", Icons.format_quote, Colors.pink,
                        () => navigate(const QuotesScreen())),
                _buildCard("Recipes", Icons.restaurant, Colors.deepOrange,
                        () => navigate(const RecipesScreen())),
                _buildCard("Cart", Icons.shopping_cart, Colors.indigo,
                        () => navigate(const CartScreen())),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: NetworkImage(userData?["image"] ?? ""),
          ),
          const SizedBox(height: 10),
          Text(
            "${userData?["firstName"]} ${userData?["lastName"]}",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            userData?["email"] ?? "",
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                infoRow("Username", userData?["username"]),
                infoRow("Gender", userData?["gender"]),
                infoRow("Phone", userData?["phone"]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: color,
              radius: 22,
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget infoRow(String title, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          Text(value?.toString() ?? "-", style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}