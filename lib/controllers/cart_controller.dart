import 'package:get/get.dart';
import '../data/models/cart_model.dart';
import '../routes/app_routes.dart';
import '../services/cart_service.dart';
import '../utils/app_helpers.dart';

class CartController extends GetxController {
  final CartService _cartService = Get.find<CartService>();

  List<CartItemModel> get cartItems => _cartService.cartItems;
  double get subtotal => _cartService.subtotal;
  double get deliveryFee => _cartService.deliveryFee;
  double get tax => _cartService.tax;
  double get total => _cartService.total;
  int get totalItems => _cartService.totalItems;

  void increment(String itemId) {
    final item =
        cartItems.firstWhereOrNull((item) => item.id == itemId);
    if (item != null) {
      _cartService.updateQuantity(itemId, item.quantity + 1);
    }
  }

  void decrement(String itemId) {
    final item =
        cartItems.firstWhereOrNull((item) => item.id == itemId);
    if (item != null) {
      if (item.quantity > 1) {
        _cartService.updateQuantity(itemId, item.quantity - 1);
      } else {
        removeItem(itemId);
      }
    }
  }

  void removeItem(String itemId) {
    _cartService.removeItem(itemId);
    AppHelpers.showSnackbar(
      title: 'Removed',
      message: 'Item removed from cart',
      type: SnackbarType.info,
    );
  }

  void clearCart() {
    _cartService.clearCart();
  }

  void goToCheckout() {
    if (cartItems.isEmpty) {
      AppHelpers.showSnackbar(
        title: 'Cart is Empty',
        message: 'Add items to your cart first',
        type: SnackbarType.warning,
      );
      return;
    }
    Get.toNamed(AppRoutes.checkout);
  }
}
