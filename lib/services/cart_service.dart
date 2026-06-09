import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:uuid/uuid.dart';
import '../data/models/cart_model.dart';
import '../data/models/product_model.dart';
import '../utils/app_constants.dart';

class CartService extends GetxService {
  final _storage = GetStorage();
  final _uuid = const Uuid();

  final RxList<CartItemModel> cartItems = <CartItemModel>[].obs;

  Future<CartService> init() async {
    _loadCart();
    return this;
  }

  void _loadCart() {
    final cartJson = _storage.read<String>(AppConstants.cartKey);
    if (cartJson != null) {
      try {
        cartItems.value = CartModel.fromJsonString(cartJson);
      } catch (_) {
        cartItems.clear();
      }
    }
  }

  void _saveCart() {
    final model = CartModel(items: cartItems.toList());
    _storage.write(AppConstants.cartKey, model.toJsonString());
  }

  void addItem(ProductModel product, {int quantity = 1, String? instructions}) {
    final existingIndex =
        cartItems.indexWhere((item) => item.product.id == product.id);

    if (existingIndex >= 0) {
      cartItems[existingIndex].quantity += quantity;
      cartItems.refresh();
    } else {
      cartItems.add(CartItemModel(
        id: _uuid.v4(),
        product: product,
        quantity: quantity,
        specialInstructions: instructions,
      ));
    }
    _saveCart();
  }

  void removeItem(String itemId) {
    cartItems.removeWhere((item) => item.id == itemId);
    _saveCart();
  }

  void updateQuantity(String itemId, int quantity) {
    if (quantity <= 0) {
      removeItem(itemId);
      return;
    }
    final index = cartItems.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      cartItems[index] = cartItems[index].copyWith(quantity: quantity);
      cartItems.refresh();
      _saveCart();
    }
  }

  void clearCart() {
    cartItems.clear();
    _storage.remove(AppConstants.cartKey);
  }

  int get totalItems => cartItems.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal =>
      cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  double get deliveryFee =>
      subtotal >= AppConstants.freeDeliveryThreshold ? 0 : AppConstants.deliveryFee;
  double get tax => subtotal * AppConstants.taxRate;
  double get total => subtotal + deliveryFee + tax;

  bool isInCart(String productId) =>
      cartItems.any((item) => item.product.id == productId);

  int getQuantityForProduct(String productId) {
    final item = cartItems.firstWhereOrNull(
        (item) => item.product.id == productId);
    return item?.quantity ?? 0;
  }
}
