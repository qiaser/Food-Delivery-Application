import 'package:get/get.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../services/notification_service.dart';
import '../services/order_service.dart';
import '../services/payment_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.putAsync<AuthService>(() => AuthService().init());
    Get.putAsync<CartService>(() => CartService().init());
    Get.putAsync<NotificationService>(() => NotificationService().init());
    Get.putAsync<OrderService>(() => OrderService().init());
    Get.putAsync<PaymentService>(() => PaymentService().init());
  }
}
