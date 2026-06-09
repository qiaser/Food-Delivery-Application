import 'dart:convert';
import 'product_model.dart';

class CartItemModel {
  final String id;
  final ProductModel product;
  int quantity;
  final String? specialInstructions;

  CartItemModel({
    required this.id,
    required this.product,
    required this.quantity,
    this.specialInstructions,
  });

  double get totalPrice => product.effectivePrice * quantity;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product': product.toJson(),
      'quantity': quantity,
      'specialInstructions': specialInstructions,
    };
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] ?? '',
      product: ProductModel.fromJson(json['product']),
      quantity: json['quantity'] ?? 1,
      specialInstructions: json['specialInstructions'],
    );
  }

  CartItemModel copyWith({int? quantity, String? specialInstructions}) {
    return CartItemModel(
      id: id,
      product: product,
      quantity: quantity ?? this.quantity,
      specialInstructions: specialInstructions ?? this.specialInstructions,
    );
  }
}

class CartModel {
  final List<CartItemModel> items;

  CartModel({required this.items});

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal =>
      items.fold(0, (sum, item) => sum + item.totalPrice);

  String toJsonString() =>
      jsonEncode(items.map((item) => item.toJson()).toList());

  static List<CartItemModel> fromJsonString(String jsonString) {
    final List<dynamic> list = jsonDecode(jsonString);
    return list.map((item) => CartItemModel.fromJson(item)).toList();
  }
}
