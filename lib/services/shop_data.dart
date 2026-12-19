import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/products_data.dart';
import '../models/order.dart';
import '../models/product.dart';

/// The cart, favorites and orders of one user.
/// MainScreen creates one object and gives it to all the screens,
/// so they all read and change the same data.
class ShopData {
  static const double deliveryPrice = 25;
  static const double freeDeliveryFrom = 500;
  static const int maxQuantity = 20;

  final String userEmail;
  final Map<String, int> cart = {}; // product id -> quantity
  final List<String> favorites = []; // product ids
  final List<Order> orders = []; // newest first

  ShopData(this.userEmail);

  // ---------- Cart ----------

  List<Product> get cartProducts =>
      allProducts.where((product) => cart.containsKey(product.id)).toList();

  int quantityOf(Product product) => cart[product.id] ?? 0;

  int get cartCount {
    int count = 0;
    for (final quantity in cart.values) {
      count += quantity;
    }
    return count;
  }

  double get subtotal {
    double sum = 0;
    for (final product in cartProducts) {
      sum += product.price * quantityOf(product);
    }
    return sum;
  }

  double get deliveryFee =>
      cart.isEmpty || subtotal >= freeDeliveryFrom ? 0 : deliveryPrice;

  double get total => subtotal + deliveryFee;

  /// Sets the quantity. Zero or less removes the product from the cart.
  Future<void> setQuantity(Product product, int quantity) async {
    if (quantity <= 0) {
      cart.remove(product.id);
    } else {
      cart[product.id] = quantity > maxQuantity ? maxQuantity : quantity;
    }
    await save();
  }

  Future<void> addToCart(Product product, [int quantity = 1]) =>
      setQuantity(product, quantityOf(product) + quantity);

  Future<void> clearCart() async {
    cart.clear();
    await save();
  }

  // ---------- Favorites ----------

  bool isFavorite(Product product) => favorites.contains(product.id);

  Future<void> toggleFavorite(Product product) async {
    if (isFavorite(product)) {
      favorites.remove(product.id);
    } else {
      favorites.add(product.id);
    }
    await save();
  }

  // ---------- Orders ----------

  /// Turns the cart into an order, then empties the cart.
  Future<Order> placeOrder({
    required String customerName,
    required String phone,
    required String address,
    required String deliverySlot,
    required String paymentMethod,
  }) async {
    final List<OrderItem> items = [];
    for (final product in cartProducts) {
      items.add(OrderItem(
        productId: product.id,
        name: product.name,
        price: product.price,
        quantity: quantityOf(product),
      ));
    }
    final order = Order(
      id: 'FC-${1001 + orders.length}',
      date: DateTime.now(),
      items: items,
      deliveryFee: deliveryFee,
      customerName: customerName,
      phone: phone,
      address: address,
      deliverySlot: deliverySlot,
      paymentMethod: paymentMethod,
    );
    orders.insert(0, order);
    cart.clear();
    await save();
    return order;
  }

  Future<void> changeOrderStatus(Order order, String status) async {
    order.status = status;
    await save();
  }

  /// Puts the products of an old order in the cart again.
  Future<void> reorder(Order order) async {
    for (final item in order.items) {
      for (final product in allProducts) {
        if (product.id == item.productId) {
          await addToCart(product, item.quantity);
        }
      }
    }
  }

  // ---------- Saving on the phone ----------

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString('shop_$userEmail');
    if (text == null) return;

    final Map<String, dynamic> json = jsonDecode(text);
    cart.clear();
    favorites.clear();
    orders.clear();
    cart.addAll(Map<String, int>.from(json['cart']));
    favorites.addAll(List<String>.from(json['favorites']));
    for (final order in json['orders']) {
      orders.add(Order.fromJson(order));
    }
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'shop_$userEmail',
      jsonEncode({
        'cart': cart,
        'favorites': favorites,
        'orders': orders.map((order) => order.toJson()).toList(),
      }),
    );
  }
}
