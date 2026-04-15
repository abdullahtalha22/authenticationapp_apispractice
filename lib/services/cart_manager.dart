// Global cart state — accessible from anywhere in the app
class CartManager {
  static final List<Map<String, dynamic>> cartItems = [];

  static void addItem(Map<String, dynamic> product) {
    // Check if item already exists
    final existing = cartItems.indexWhere((item) => item["id"] == product["id"]);
    if (existing != -1) {
      cartItems[existing]["quantity"] = (cartItems[existing]["quantity"] ?? 1) + 1;
    } else {
      cartItems.add({...product, "quantity": 1});
    }
  }

  static void removeItem(int index) {
    cartItems.removeAt(index);
  }

  static void clearCart() {
    cartItems.clear();
  }

  static double get total => cartItems.fold(
    0,
        (sum, item) => sum + ((item["price"] ?? 0) * (item["quantity"] ?? 1)),
  );

  static int get count => cartItems.length;
}