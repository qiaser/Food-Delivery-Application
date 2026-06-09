import 'package:get/get.dart';
import '../data/models/product_model.dart';
import '../data/repositories/mock_data_repository.dart';
import '../services/cart_service.dart';
import '../utils/app_helpers.dart';

class ProductController extends GetxController {
  final CartService _cartService = Get.find<CartService>();
  final RxInt quantity = 1.obs;
  final RxBool isLoading = false.obs;

  void incrementQuantity() {
    quantity.value++;
  }

  void decrementQuantity() {
    if (quantity.value > 1) quantity.value--;
  }

  void resetQuantity() {
    quantity.value = 1;
  }

  void addToCart(ProductModel product) {
    _cartService.addItem(product, quantity: quantity.value);
    AppHelpers.showSnackbar(
      title: '🛒 Added to Cart',
      message: '${product.name} x${quantity.value} added!',
      type: SnackbarType.success,
    );
    resetQuantity();
  }

  void quickAddToCart(ProductModel product) {
    _cartService.addItem(product, quantity: 1);
    AppHelpers.showSnackbar(
      title: '🛒 Added!',
      message: product.name,
      type: SnackbarType.success,
    );
  }

  bool isInCart(String productId) => _cartService.isInCart(productId);
  int getCartQuantity(String productId) =>
      _cartService.getQuantityForProduct(productId);

  List<ProductModel> getSimilarProducts(ProductModel product) {
    return MockDataRepository.getProductsByCategory(product.categoryId)
        .where((p) => p.id != product.id)
        .take(4)
        .toList();
  }
}
