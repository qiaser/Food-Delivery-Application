import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../data/models/order_model.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../services/order_service.dart';
import '../services/payment_service.dart';
import '../utils/app_helpers.dart';

class OrderController extends GetxController {
  final OrderService _orderService = Get.find<OrderService>();
  final CartService _cartService = Get.find<CartService>();
  final AuthService _authService = Get.find<AuthService>();
  final PaymentService _paymentService = Get.find<PaymentService>();
  final _storage = GetStorage();

  static const _activeOrderIdKey = 'active_order_id';

  final RxBool isPlacingOrder = false.obs;
  final Rx<OrderModel?> activeOrder = Rx<OrderModel?>(null);
  final RxString deliveryAddress = ''.obs;
  final RxString selectedPaymentMethod = 'card'.obs;
  final RxBool promoApplied = false.obs;
  final RxDouble discount = 0.0.obs;

  final addressController = TextEditingController();
  final notesController = TextEditingController();

  List<OrderModel> get orders => _orderService.orders;
  List<OrderModel> get activeOrders => _orderService.getActiveOrders();
  List<OrderModel> get pastOrders => _orderService.getPastOrders();

  @override
  void onInit() {
    super.onInit();

    // Pre-fill address from user profile
    final user = _authService.currentUser.value;
    if (user?.address != null) {
      deliveryAddress.value = user!.address!;
      addressController.text = user.address!;
    }

    // ── KEY FIX ────────────────────────────────────────────────────────
    // When OrderController is re-created (after Get.offAllNamed destroys it),
    // restore the last active order from persistent storage so Track Order
    // screen always finds it.
    _restoreActiveOrder();
    // ────────────────────────────────────────────────────────────────────
  }

  /// Reads the last placed order ID from storage and loads it from OrderService.
  void _restoreActiveOrder() {
    final savedOrderId = _storage.read<String>(_activeOrderIdKey);
    if (savedOrderId != null && savedOrderId.isNotEmpty) {
      // Wait until OrderService has loaded its orders from storage
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final order = _orderService.getOrderById(savedOrderId);
        if (order != null &&
            order.status != OrderStatus.delivered &&
            order.status != OrderStatus.cancelled) {
          activeOrder.value = order;
        } else {
          // Order is done — clear the saved ID
          _storage.remove(_activeOrderIdKey);
        }
      });
    }
  }

  @override
  void onClose() {
    addressController.dispose();
    notesController.dispose();
    super.onClose();
  }

  void selectPaymentMethod(String method) {
    selectedPaymentMethod.value = method;
  }

  void applyPromoCode(String code) {
    if (code.toUpperCase() == 'FIRST20') {
      promoApplied.value = true;
      discount.value = _cartService.subtotal * 0.20;
      AppHelpers.showSnackbar(
        title: '🎉 Promo Applied!',
        message: '20% discount applied to your order',
        type: SnackbarType.success,
      );
    } else {
      promoApplied.value = false;
      discount.value = 0;
      AppHelpers.showSnackbar(
        title: 'Invalid Code',
        message: 'This promo code is not valid',
        type: SnackbarType.error,
      );
    }
  }

  double get finalTotal => _cartService.total - discount.value;

  Future<void> placeOrder() async {
    if (addressController.text.trim().isEmpty) {
      AppHelpers.showSnackbar(
        title: 'Address Required',
        message: 'Please enter a delivery address',
        type: SnackbarType.warning,
      );
      return;
    }

    isPlacingOrder.value = true;

    try {
      // Process card payment via Stripe
      if (selectedPaymentMethod.value == 'card') {
        final paymentResult = await _paymentService.processPayment(
          amount: finalTotal,
          currency: 'usd',
          customerEmail: _authService.currentUser.value?.email ?? '',
        );

        if (!paymentResult.success) {
          AppHelpers.showSnackbar(
            title: 'Payment Failed',
            message: paymentResult.error ?? 'Payment could not be processed',
            type: SnackbarType.error,
          );
          return;
        }
      }

      // Place order in OrderService
      final order = await _orderService.placeOrder(
        items: _cartService.cartItems.toList(),
        subtotal: _cartService.subtotal,
        deliveryFee: _cartService.deliveryFee,
        tax: _cartService.tax,
        deliveryAddress: addressController.text.trim(),
        paymentMethod: selectedPaymentMethod.value,
        paymentIntentId: _paymentService.lastPaymentIntentId,
        notes: notesController.text.trim().isEmpty
            ? null
            : notesController.text.trim(),
      );

      activeOrder.value = order;

      // ── KEY FIX ──────────────────────────────────────────────────────
      // Persist the order ID so when Get.offAllNamed re-creates
      // OrderController, _restoreActiveOrder() can find this order.
      await _storage.write(_activeOrderIdKey, order.id);
      // ─────────────────────────────────────────────────────────────────

      _cartService.clearCart();
      _paymentService.resetStatus();

      Get.offAllNamed(AppRoutes.orderSuccess);
    } catch (e) {
      AppHelpers.showSnackbar(
        title: 'Order Failed',
        message: e.toString(),
        type: SnackbarType.error,
      );
    } finally {
      isPlacingOrder.value = false;
    }
  }

  OrderModel? getOrderById(String orderId) =>
      _orderService.getOrderById(orderId);

  void trackOrder(OrderModel order) {
    activeOrder.value = order;
    // Save as active so tracking screen always finds it
    _storage.write(_activeOrderIdKey, order.id);
    Get.toNamed(AppRoutes.orderTracking);
  }
}
