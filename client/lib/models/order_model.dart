import 'package:queue_less/models/cart_item_model.dart';

enum OrderStatus {
  placed,
  preparing,
  ready,
  collected,
}

extension OrderStatusExtension on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.placed:
        return "Order Placed";
      case OrderStatus.preparing:
        return "Preparing";
      case OrderStatus.ready:
        return "Ready for Pickup";
      case OrderStatus.collected:
        return "Collected";
    }
  }

  int get stepIndex {
    switch (this) {
      case OrderStatus.placed:
        return 0;
      case OrderStatus.preparing:
        return 1;
      case OrderStatus.ready:
        return 2;
      case OrderStatus.collected:
        return 3;
    }
  }
}

class OrderModel {
  final String id;
  final String token;
  final List<CartItem> items;
  final double subtotal;
  final double fee;
  final double totalAmount;
  final String paymentMethod;
  final String counter;
  final String? note;
  final DateTime createdAt;
  final int estimatedPrepMinutes;

  OrderModel({
    required this.id,
    required this.token,
    required this.items,
    required this.subtotal,
    required this.fee,
    required this.totalAmount,
    required this.paymentMethod,
    this.counter = "Main Campus Canteen - Counter 2",
    this.note,
    required this.createdAt,
    this.estimatedPrepMinutes = 12,
  });

  /// Computes the current status dynamically based on elapsed time from placement.
  OrderStatus get status {
    final elapsed = DateTime.now().difference(createdAt).inMinutes;
    if (elapsed < 2) {
      return OrderStatus.placed;
    } else if (elapsed < estimatedPrepMinutes) {
      return OrderStatus.preparing;
    } else if (elapsed < estimatedPrepMinutes + 10) {
      return OrderStatus.ready;
    } else {
      return OrderStatus.collected;
    }
  }

  /// Remaining minutes for preparation
  int get remainingMinutes {
    final elapsed = DateTime.now().difference(createdAt).inMinutes;
    final remaining = estimatedPrepMinutes - elapsed;
    return remaining > 0 ? remaining : 0;
  }

  bool get isActive => status != OrderStatus.collected;

  Map<String, dynamic> toJson() => {
    "id": id,
    "token": token,
    "items": items.map((i) => i.toJson()).toList(),
    "subtotal": subtotal,
    "fee": fee,
    "totalAmount": totalAmount,
    "paymentMethod": paymentMethod,
    "counter": counter,
    "note": note,
    "createdAt": createdAt.toIso8601String(),
    "estimatedPrepMinutes": estimatedPrepMinutes,
  };

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
    id: json["id"] ?? "",
    token: json["token"] ?? "",
    items: (json["items"] as List<dynamic>?)
            ?.map((i) => CartItem.fromJson(i))
            .toList() ??
        [],
    subtotal: (json["subtotal"] as num?)?.toDouble() ?? 0.0,
    fee: (json["fee"] as num?)?.toDouble() ?? 0.0,
    totalAmount: (json["totalAmount"] as num?)?.toDouble() ?? 0.0,
    paymentMethod: json["paymentMethod"] ?? "Pay at Counter",
    counter: json["counter"] ?? "Main Campus Canteen - Counter 2",
    note: json["note"],
    createdAt: json["createdAt"] != null
        ? DateTime.parse(json["createdAt"])
        : DateTime.now(),
    estimatedPrepMinutes: json["estimatedPrepMinutes"] ?? 12,
  );
}

