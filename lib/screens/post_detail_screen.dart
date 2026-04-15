import 'package:flutter/material.dart';
import '../services/posts_service.dart';
import '../services/comments_service.dart';

// Receives postId from the posts list, fetches full post + its comments
class PostDetailScreen extends StatefulWidget {
  final int postId;
  const PostDetailScreen({super.key, required this.postId});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  Map<String, dynamic>? post;
  List comments = [];
  bool loading = true;
  bool submittingComment = false;

  // Controller for the "add comment" text field
  final TextEditingController commentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    commentCtrl.dispose(); // always dispose controllers to free memory
    super.dispose();
  }

  // Calls TWO APIs at the same time using Future.wait for efficiency:
  // 1. GET https://dummyjson.com/posts/{id}
  // 2. GET https://dummyjson.com/posts/{id}/comments
  Future<void> loadData() async {
    final results = await Future.wait([
      PostsService.getPost(widget.postId),
      PostsService.getPostComments(widget.postId),
    ]);
    if (!mounted) return;
    setState(() {
      post = results[0] as Map<String, dynamic>;
      comments = results[1] as List;
      loading = false;
    });
  }

  // Calls: POST https://dummyjson.com/comments/add
  // Simulated — server won't really save it but returns the new comment object
  Future<void> addComment() async {
    if (commentCtrl.text.trim().isEmpty) return;
    setState(() => submittingComment = true);

    final newComment = await CommentsService.addComment(
      body: commentCtrl.text.trim(),
      postId: widget.postId,
      userId: 1, // emilys is user 1
    );

    if (!mounted) return;
    commentCtrl.clear();
    setState(() {
      // Insert new comment at the top so user sees it immediately
      comments.insert(0, newComment);
      submittingComment = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Comment added!"),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Post Detail"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : post == null
          ? const Center(child: Text("Post not found"))
          : Column(
        children: [
          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Post card
                  _buildPostCard(),

                  const SizedBox(height: 24),

                  // Comments header
                  Row(
                    children: [
                      const Icon(Icons.comment, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        "Comments (${comments.length})",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Comments list
                  comments.isEmpty
                      ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text("No comments yet",
                          style:
                          TextStyle(color: Colors.grey)),
                    ),
                  )
                      : ListView.builder(
                    shrinkWrap: true,
                    physics:
                    const NeverScrollableScrollPhysics(),
                    itemCount: comments.length,
                    itemBuilder: (context, i) =>
                        _buildCommentCard(comments[i]),
                  ),

                  const SizedBox(height: 80), // space for bottom bar
                ],
              ),
            ),
          ),

          // Fixed bottom: Add Comment input
          _buildAddCommentBar(),
        ],
      ),
    );
  }

  // The main post card with title, body, tags, reactions, views
  Widget _buildPostCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            post!["title"] ?? "",
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 14),

          // Full body text
          Text(
            post!["body"] ?? "",
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 15,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 16),

          // Tags
          if ((post!["tags"] as List? ?? []).isNotEmpty) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: (post!["tags"] as List)
                  .map((tag) => Chip(
                label: Text("#$tag",
                    style: const TextStyle(
                        fontSize: 11, color: Colors.blue)),
                backgroundColor: Colors.blue.shade50,
                padding: EdgeInsets.zero,
                materialTapTargetSize:
                MaterialTapTargetSize.shrinkWrap,
              ))
                  .toList(),
            ),
            const SizedBox(height: 14),
          ],

          // Divider before stats
          const Divider(),
          const SizedBox(height: 8),

          // Reactions + Views row
          Row(
            children: [
              // Likes
              _reactionChip(
                Icons.thumb_up,
                "${post!["reactions"]?["likes"] ?? 0}",
                Colors.blue,
              ),
              const SizedBox(width: 10),
              // Dislikes
              _reactionChip(
                Icons.thumb_down,
                "${post!["reactions"]?["dislikes"] ?? 0}",
                Colors.red,
              ),
              const Spacer(),
              // Views
              const Icon(Icons.visibility, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                "${post!["views"] ?? 0} views",
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Small pill-shaped chip for likes/dislikes
  Widget _reactionChip(IconData icon, String count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(count, style: TextStyle(color: color, fontSize: 13)),
        ],
      ),
    );
  }

  // Each comment card
  Widget _buildCommentCard(Map comment) {
    final username = comment["user"]?["username"] ?? "User";
    final body = comment["body"] ?? "";
    final firstLetter = username[0].toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.03), blurRadius: 5),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar with first letter of username
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.indigo.shade100,
            child: Text(
              firstLetter,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.indigo),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  username,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(body,
                    style:
                    const TextStyle(fontSize: 14, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Fixed bottom bar with text field + send button
  Widget _buildAddCommentBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: commentCtrl,
              decoration: InputDecoration(
                hintText: "Write a comment...",
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Send button — shows spinner while submitting
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.indigo,
            child: submittingComment
                ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2),
            )
                : IconButton(
              icon: const Icon(Icons.send, color: Colors.white, size: 18),
              onPressed: addComment,
            ),
          ),
        ],
      ),
    );
  }
}