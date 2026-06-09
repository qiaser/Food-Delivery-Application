import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/home_controller.dart';
import '../../services/cart_service.dart';
import '../../services/notification_service.dart';
import '../../utils/app_theme.dart';
import '../cart/cart_screen.dart';
import '../notifications/notifications_screen.dart';
import '../orders/order_history_screen.dart';
import '../profile/profile_screen.dart';
import 'home_tab.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Static tabs — never rebuilt, each wrapped in RepaintBoundary
  static final List<Widget> _tabs = [
    RepaintBoundary(child: HomeTab()),
    RepaintBoundary(child: CartScreen(isTab: true)),
    RepaintBoundary(child: OrderHistoryScreen(isTab: true)),
    RepaintBoundary(child: NotificationsScreen(isTab: true)),
    RepaintBoundary(child: ProfileScreen(isTab: true)),
  ];

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();

    return Scaffold(
      body: Obx(() => IndexedStack(
            index: homeController.currentNavIndex.value,
            children: _tabs,
          )),
      bottomNavigationBar: _BottomNavBar(controller: homeController),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  final HomeController controller;
  const _BottomNavBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    final cartService = Get.find<CartService>();
    final notifService = Get.find<NotificationService>();

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        child: Obx(() => BottomNavigationBar(
              currentIndex: controller.currentNavIndex.value,
              onTap: controller.changeNavIndex,
              elevation: 0,
              backgroundColor: Colors.transparent,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: AppTheme.primary,
              unselectedItemColor: AppTheme.textHint,
              selectedLabelStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 11, fontWeight: FontWeight.w600),
              unselectedLabelStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 11),
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: _BadgeIcon(icon: Icons.shopping_cart_outlined, count: cartService.totalItems),
                  activeIcon: _BadgeIcon(icon: Icons.shopping_cart_rounded, count: cartService.totalItems, isActive: true),
                  label: 'Cart',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.receipt_long_outlined),
                  activeIcon: Icon(Icons.receipt_long_rounded),
                  label: 'Orders',
                ),
                BottomNavigationBarItem(
                  icon: _BadgeIcon(icon: Icons.notifications_outlined, count: notifService.unreadCount),
                  activeIcon: _BadgeIcon(icon: Icons.notifications_rounded, count: notifService.unreadCount, isActive: true),
                  label: 'Alerts',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline_rounded),
                  activeIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            )),
      ),
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  final IconData icon;
  final int count;
  final bool isActive;

  const _BadgeIcon({required this.icon, required this.count, this.isActive = false});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        if (count > 0)
          Positioned(
            right: -6,
            top: -4,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                count > 9 ? '9+' : '$count',
                style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
