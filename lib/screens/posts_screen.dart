import 'package:flutter/material.dart';
import '../services/posts_service.dart';
import 'post_detail_screen.dart';

class PostsScreen extends StatefulWidget {
  const PostsScreen({super.key});

  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
  List posts = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadPosts();
  }

  Future<void> loadPosts() async {
    posts = await PostsService.getAllPosts();
    if (!mounted) return;
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Posts"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: posts.length,
        itemBuilder: (context, i) {
          final p = posts[i];
          // Entire card is tappable — navigates to PostDetailScreen
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                // Pass the post ID — detail screen fetches full data
                builder: (_) => PostDetailScreen(postId: p["id"]),
              ),
            ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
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
                  // Post title
                  Text(
                    p["title"] ?? "",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  // Preview of body (3 lines max)
                  Text(
                    p["body"] ?? "",
                    style: const TextStyle(color: Colors.grey),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  // Tags
                  Wrap(
                    spacing: 6,
                    children: List<Widget>.from(
                      (p["tags"] ?? []).map(
                            (tag) => Chip(
                          label: Text("#$tag",
                              style: const TextStyle(fontSize: 11)),
                          backgroundColor: Colors.blue.shade50,
                          padding: EdgeInsets.zero,
                          materialTapTargetSize:
                          MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Reactions row + "Read more" hint
                  Row(
                    children: [
                      const Icon(Icons.thumb_up,
                          size: 14, color: Colors.grey),
                      Text(" ${p["reactions"]?["likes"] ?? 0}  "),
                      const Icon(Icons.thumb_down,
                          size: 14, color: Colors.grey),
                      Text(" ${p["reactions"]?["dislikes"] ?? 0}"),
                      const SizedBox(width: 8),
                      const Icon(Icons.visibility,
                          size: 14, color: Colors.grey),
                      Text(" ${p["views"] ?? 0}"),
                      const Spacer(),
                      // Read more hint
                      const Text(
                        "Read more",
                        style: TextStyle(
                          color: Colors.indigo,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios,
                          size: 12, color: Colors.indigo),
                    ],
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