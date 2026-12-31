import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:queue_less/models/cart_item_model.dart';
import 'package:queue_less/models/food_items_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartService extends ChangeNotifier {
  static final CartService _instance = CartService._internal();
  factory CartService() => _instance;

  CartService._internal() {
    _loadCart();
  }

  final Map<int, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  int get totalCount => _items.values.fold(0, (sum, i) => sum + i.quantity);

  double get subtotal =>
      _items.values.fold(0.0, (sum, i) => sum + i.totalPrice);

  double get packagingFee => _items.isEmpty ? 0.0 : 5.0;

  double get totalAmount => subtotal + packagingFee;

  bool get isEmpty => _items.isEmpty;

  bool isInCart(int itemId) => _items.containsKey(itemId);

  int getQuantity(int itemId) => _items[itemId]?.quantity ?? 0;

  void addItem(
    GetAllFoodItemsModel item, {
    int quantity = 1,
    String? instructions,
  }) {
    if (_items.containsKey(item.id)) {
      _items[item.id]!.quantity += quantity;
      if (instructions != null && instructions.isNotEmpty) {
        _items[item.id]!.instructions = instructions;
      }
    } else {
      _items[item.id] = CartItem(
        item: item,
        quantity: quantity,
        instructions: instructions,
      );
    }
    _saveCart();
    notifyListeners();
  }

  void updateQuantity(int itemId, int quantity) {
    if (!_items.containsKey(itemId)) return;
    if (quantity <= 0) {
      _items.remove(itemId);
    } else {
      _items[itemId]!.quantity = quantity;
    }
    _saveCart();
    notifyListeners();
  }

  void removeItem(int itemId) {
    _items.remove(itemId);
    _saveCart();
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _saveCart();
    notifyListeners();
  }

  Future<void> _saveCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = _items.values.map((i) => i.toJson()).toList();
      await prefs.setString("cart_items", jsonEncode(list));
    } catch (_) {}
  }

  Future<void> _loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString("cart_items");
      if (data != null && data.isNotEmpty) {
        final List<dynamic> list = jsonDecode(data);
        _items.clear();
        for (final item in list) {
          final cartItem = CartItem.fromJson(item);
          _items[cartItem.item.id] = cartItem;
        }
        notifyListeners();
      }
    } catch (_) {}
  }
}

