import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, required this.quantity});

  double get subtotal => product.price * quantity;

  Map<String, dynamic> toJson() => {
    'productId': product.productId,
    'productName': product.name,
    'price': product.price,
    'quantity': quantity,
    'imageUrl': product.imageUrl,
    'stock': product.stock,
    // Store minimal product data needed for cart
  };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    // Reconstruct a minimal Product object from saved data
    final product = Product(
      productId: json['productId'] ?? '',
      name: json['productName'] ?? '',
      description: '',
      price: (json['price'] ?? 0).toDouble(),
      category: '',
      brand: '',
      stock: json['stock'] ?? 0,
      imageUrl: json['imageUrl'] ?? '',
      rating: 0,
      reviewCount: 0,
      isAvailable: true,
      createdAt: DateTime.now(),
    );
    return CartItem(product: product, quantity: json['quantity'] ?? 1);
  }
}

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};
  String _customerId = '';

  Map<String, CartItem> get items => _items;

  int get itemCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount {
    return _items.values.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  // Set current user and load their cart
  Future<void> setCustomerId(String customerId) async {
    if (_customerId == customerId) return;

    _customerId = customerId;
    await _loadCart();
  }

  // Load cart from SharedPreferences for current user
  Future<void> _loadCart() async {
    if (_customerId.isEmpty) {
      _items.clear();
      notifyListeners();
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final cartKey = 'cart_$_customerId';
    final cartJson = prefs.getString(cartKey);

    _items.clear();

    if (cartJson != null && cartJson.isNotEmpty) {
      try {
        final Map<String, dynamic> decoded = json.decode(cartJson);
        decoded.forEach((key, value) {
          _items[key] = CartItem.fromJson(value);
        });
      } catch (e) {
        print('Error loading cart: $e');
      }
    }

    notifyListeners();
  }

  // Save cart to SharedPreferences for current user
  Future<void> _saveCart() async {
    if (_customerId.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final cartKey = 'cart_$_customerId';

    final Map<String, dynamic> cartData = {};
    _items.forEach((key, value) {
      cartData[key] = value.toJson();
    });

    await prefs.setString(cartKey, json.encode(cartData));
  }

  void addItem(Product product, int quantity) {
    if (_items.containsKey(product.productId)) {
      _items[product.productId]!.quantity += quantity;
    } else {
      _items[product.productId] = CartItem(
        product: product,
        quantity: quantity,
      );
    }
    _saveCart();
    notifyListeners();
  }

  void updateQuantity(String productId, int newQuantity) {
    if (_items.containsKey(productId)) {
      if (newQuantity <= 0) {
        _items.remove(productId);
      } else {
        _items[productId]!.quantity = newQuantity;
      }
      _saveCart();
      notifyListeners();
    }
  }

  void removeItem(String productId) {
    _items.remove(productId);
    _saveCart();
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _saveCart();
    notifyListeners();
  }

  List<CartItem> get cartItems => _items.values.toList();
}
