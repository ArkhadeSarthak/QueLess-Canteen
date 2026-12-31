import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:queue_less/models/cart_item_model.dart';
import 'package:queue_less/models/order_model.dart';
import 'package:queue_less/services/cart_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrderService extends ChangeNotifier {
  static final OrderService _instance = OrderService._internal();
  factory OrderService() => _instance;

  OrderService._internal() {
    _loadOrders();
  }

  final List<OrderModel> _orders = [];

  List<OrderModel> get allOrders => List.unmodifiable(_orders);

  OrderModel? get activeOrder {
    try {
      return _orders.firstWhere((o) => o.isActive);
    } catch (_) {
      return null;
    }
  }

  List<OrderModel> get completedOrders =>
      _orders.where((o) => !o.isActive).toList();

  Future<OrderModel> placeOrder({
    required List<CartItem> items,
    required double subtotal,
    required double fee,
    required double totalAmount,
    required String paymentMethod,
    String counter = "Main Campus Canteen - Counter 2",
    String? note,
  }) async {
    final randomNum = Random().nextInt(900) + 100;
    final token = "Q-${Random().nextInt(90) + 10}";
    final orderId = "#$randomNum";

    final newOrder = OrderModel(
      id: orderId,
      token: token,
      items: List.from(items),
      subtotal: subtotal,
      fee: fee,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      counter: counter,
      note: note,
      createdAt: DateTime.now(),
      estimatedPrepMinutes: 10 + Random().nextInt(5), // 10-14 mins
    );

    _orders.insert(0, newOrder);
    await _saveOrders();
    notifyListeners();
    return newOrder;
  }

  void reorder(OrderModel order) {
    final cart = CartService();
    for (final item in order.items) {
      cart.addItem(item.item, quantity: item.quantity);
    }
  }

  Future<void> _saveOrders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = _orders.map((o) => o.toJson()).toList();
      await prefs.setString("order_history", jsonEncode(list));
    } catch (_) {}
  }

  Future<void> _loadOrders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString("order_history");
      if (data != null && data.isNotEmpty) {
        final List<dynamic> list = jsonDecode(data);
        _orders.clear();
        for (final item in list) {
          _orders.add(OrderModel.fromJson(item));
        }
        notifyListeners();
      }
    } catch (_) {}
  }
}

