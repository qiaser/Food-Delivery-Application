import 'dart:convert';
import 'dart:async';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:uuid/uuid.dart';
import '../data/models/order_model.dart';
import '../data/models/cart_model.dart';
import '../utils/app_constants.dart';
import 'notification_service.dart';

class OrderService extends GetxService {
  final _storage = GetStorage();
  final _uuid = const Uuid();
  final RxList<OrderModel> orders = <OrderModel>[].obs;
  Timer? _trackingTimer;

  Future<OrderService> init() async {
    _loadOrders();
    return this;
  }

  void _loadOrders() {
    final ordersJson = _storage.read<List>(AppConstants.ordersKey);
    if (ordersJson != null) {
      try {
        orders.value = ordersJson
            .map((o) => OrderModel.fromJson(o as Map<String, dynamic>))
            .toList();
      } catch (_) {
        orders.clear();
      }
    }
  }

  void _saveOrders() {
    _storage.write(
        AppConstants.ordersKey, orders.map((o) => o.toJson()).toList());
  }

  Future<OrderModel> placeOrder({
    required List<CartItemModel> items,
    required double subtotal,
    required double deliveryFee,
    required double tax,
    required String deliveryAddress,
    required String paymentMethod,
    String? paymentIntentId,
    String? notes,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    final order = OrderModel(
      id: 'ORD-${_uuid.v4().substring(0, 8).toUpperCase()}',
      userId: 'current_user',
      items: items,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      tax: tax,
      total: subtotal + deliveryFee + tax,
      deliveryAddress: deliveryAddress,
      status: OrderStatus.confirmed,
      createdAt: DateTime.now(),
      estimatedDelivery: DateTime.now().add(const Duration(minutes: 35)),
      paymentIntentId: paymentIntentId,
      paymentMethod: paymentMethod,
      notes: notes,
    );

    orders.insert(0, order);
    _saveOrders();

    // Simulate order status progression
    _simulateOrderProgress(order.id);

    return order;
  }

  void _simulateOrderProgress(String orderId) {
    int step = 1;
    final statuses = [
      OrderStatus.confirmed,
      OrderStatus.preparing,
      OrderStatus.outForDelivery,
      OrderStatus.delivered,
    ];

    _trackingTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (step >= statuses.length) {
        timer.cancel();
        return;
      }

      updateOrderStatus(orderId, statuses[step]);

      final notificationService = Get.find<NotificationService>();
      notificationService.addOrderNotification(
        orderId: orderId,
        status: statuses[step],
      );

      step++;
    });
  }

  void updateOrderStatus(String orderId, OrderStatus status) {
    final index = orders.indexWhere((o) => o.id == orderId);
    if (index >= 0) {
      orders[index] = orders[index].copyWith(status: status);
      orders.refresh();
      _saveOrders();
    }
  }

  OrderModel? getOrderById(String orderId) {
    return orders.firstWhereOrNull((o) => o.id == orderId);
  }

  List<OrderModel> getActiveOrders() {
    return orders
        .where((o) =>
            o.status != OrderStatus.delivered &&
            o.status != OrderStatus.cancelled)
        .toList();
  }

  List<OrderModel> getPastOrders() {
    return orders
        .where((o) =>
            o.status == OrderStatus.delivered ||
            o.status == OrderStatus.cancelled)
        .toList();
  }

  @override
  void onClose() {
    _trackingTimer?.cancel();
    super.onClose();
  }
}
