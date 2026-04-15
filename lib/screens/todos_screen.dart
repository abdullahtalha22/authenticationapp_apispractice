import 'package:flutter/material.dart';
import '../services/todos_service.dart';

class TodosScreen extends StatefulWidget {
  const TodosScreen({super.key});

  @override
  State<TodosScreen> createState() => _TodosScreenState();
}

class _TodosScreenState extends State<TodosScreen> {
  List todos = [];
  bool loading = true;
  final TextEditingController addCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadTodos();
  }

  Future<void> loadTodos() async {
    setState(() => loading = true);
    todos = await TodosService.getAllTodos();
    setState(() => loading = false);
  }

  Future<void> addTodo() async {
    if (addCtrl.text.isEmpty) return;
    final res = await TodosService.addTodo(todo: addCtrl.text, userId: 1);
    setState(() {
      todos.insert(0, res);
      addCtrl.clear();
    });
  }

  Future<void> toggleTodo(int index) async {
    final todo = todos[index];
    final updated = await TodosService.updateTodo(todo["id"], !todo["completed"]);
    setState(() => todos[index] = updated);
  }

  Future<void> deleteTodo(int index) async {
    await TodosService.deleteTodo(todos[index]["id"]);
    setState(() => todos.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Todos"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Add Todo
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: addCtrl,
                    decoration: InputDecoration(
                      hintText: "Add a new todo...",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: addTodo,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                  ),
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ],
            ),
          ),

          // List
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: todos.length,
              itemBuilder: (context, i) {
                final t = todos[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListTile(
                    leading: Checkbox(
                      value: t["completed"] ?? false,
                      onChanged: (_) => toggleTodo(i),
                      activeColor: Colors.green,
                    ),
                    title: Text(
                      t["todo"] ?? "",
                      style: TextStyle(
                        decoration: t["completed"] == true
                            ? TextDecoration.lineThrough
                            : null,
                        color: t["completed"] == true ? Colors.grey : Colors.black,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                      onPressed: () => deleteTodo(i),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}