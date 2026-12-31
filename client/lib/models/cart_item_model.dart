import 'package:queue_less/models/food_items_model.dart';

class CartItem {
  final GetAllFoodItemsModel item;
  int quantity;
  String? instructions;

  CartItem({
    required this.item,
    this.quantity = 1,
    this.instructions,
  });

  double get totalPrice => item.price * quantity;

  Map<String, dynamic> toJson() => {
    "item": item.toJson(),
    "quantity": quantity,
    "instructions": instructions,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    item: GetAllFoodItemsModel.fromJson(json["item"]),
    quantity: json["quantity"] ?? 1,
    instructions: json["instructions"],
  );
}

