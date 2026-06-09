

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:uuid/uuid.dart';
import '../data/models/notification_model.dart';
import '../data/models/order_model.dart';
import '../utils/app_constants.dart';

class NotificationService extends GetxService {
  final _storage = GetStorage();
  final _uuid = const Uuid();
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  Future<NotificationService> init() async {
    _loadNotifications();
    // Add welcome notifications only on first app launch
    if (notifications.isEmpty) {
      _addWelcomeNotifications();
    }
    return this;
  }

  void _loadNotifications() {
    final data = _storage.read<List>(AppConstants.notificationsKey);
    if (data != null) {
      try {
        notifications.value = data
            .map((n) => NotificationModel.fromJson(n as Map<String, dynamic>))
            .toList();
      } catch (_) {
        notifications.clear();
      }
    }
  }

  void _addWelcomeNotifications() {
    final now = DateTime.now();
    addNotification(NotificationModel(
      id: _uuid.v4(),
      title: 'Welcome to FoodRush! 🎉',
      body: 'Discover amazing food nearby. Your first order gets free delivery!',
      type: NotificationType.promotion,
      createdAt: now.subtract(const Duration(minutes: 2)),
    ));
    addNotification(NotificationModel(
      id: _uuid.v4(),
      title: '20% Off Your First Order 🎟️',
      body: 'Use code FIRST20 at checkout. Valid for 7 days.',
      type: NotificationType.promotion,
      createdAt: now.subtract(const Duration(hours: 1)),
    ));
  }

  /// Called when an order status changes — triggered automatically by OrderService
  void addOrderNotification({
    required String orderId,
    required OrderStatus status,
  }) {
    addNotification(NotificationModel(
      id: _uuid.v4(),
      title: _orderTitle(status),
      body: status.description,
      type: status == OrderStatus.outForDelivery
          ? NotificationType.delivery
          : NotificationType.orderUpdate,
      createdAt: DateTime.now(),
      data: {'orderId': orderId},
    ));
  }

  void addNotification(NotificationModel notification) {
    notifications.insert(0, notification);
    _saveNotifications();
  }

  void markAsRead(String notificationId) {
    final index = notifications.indexWhere((n) => n.id == notificationId);
    if (index >= 0) {
      notifications[index] = notifications[index].copyWith(isRead: true);
      notifications.refresh();
      _saveNotifications();
    }
  }

  void markAllAsRead() {
    for (int i = 0; i < notifications.length; i++) {
      notifications[i] = notifications[i].copyWith(isRead: true);
    }
    notifications.refresh();
    _saveNotifications();
  }

  void deleteNotification(String notificationId) {
    notifications.removeWhere((n) => n.id == notificationId);
    _saveNotifications();
  }

  void clearAll() {
    notifications.clear();
    _storage.remove(AppConstants.notificationsKey);
  }

  void _saveNotifications() {
    _storage.write(
      AppConstants.notificationsKey,
      notifications.map((n) => n.toJson()).toList(),
    );
  }

  String _orderTitle(OrderStatus status) {
    switch (status) {
      case OrderStatus.confirmed:
        return '✅ Order Confirmed';
      case OrderStatus.preparing:
        return '👨‍🍳 Preparing Your Food';
      case OrderStatus.outForDelivery:
        return '🛵 Out for Delivery';
      case OrderStatus.delivered:
        return '🏠 Order Delivered!';
      case OrderStatus.cancelled:
        return '❌ Order Cancelled';
      default:
        return '📦 Order Update';
    }
  }
}
