import 'package:get/get.dart';
import '../data/models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationController extends GetxController {
  final NotificationService _notificationService =
      Get.find<NotificationService>();

  List<NotificationModel> get notifications =>
      _notificationService.notifications;
  int get unreadCount => _notificationService.unreadCount;

  void markAsRead(String id) => _notificationService.markAsRead(id);
  void markAllAsRead() => _notificationService.markAllAsRead();
  void deleteNotification(String id) =>
      _notificationService.deleteNotification(id);
  void clearAll() => _notificationService.clearAll();
}
