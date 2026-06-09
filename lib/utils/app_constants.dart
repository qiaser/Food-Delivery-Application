class AppConstants {
  // App Info
  static const String appName = 'FoodRush';
  static const String appVersion = '1.0.0';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String cartKey = 'cart_data';
  static const String onboardingKey = 'onboarding_done';
  static const String notificationsKey = 'notifications';
  static const String ordersKey = 'orders_data';

  // Stripe — replace with your actual publishable key from dashboard.stripe.com
  // Test key starts with pk_test_... | Live key starts with pk_live_...
  static const String stripePublishableKey =
      'fd';
  static const String stripeSecretKey="af";
  // API Base URL (mock)
  static const String baseUrl = 'https://api.foodrush.example.com/v1';

  // Delivery
  static const double deliveryFee = 2.99;
  static const double freeDeliveryThreshold = 30.0;
  static const double taxRate = 0.08;

  // Pagination
  static const int pageSize = 10;
}

class AppStrings {
  static const String welcomeBack = 'Welcome back!';
  static const String discoverFood = 'Discover & Order\nDelicious Food';
  static const String loginWithGoogle = 'Continue with Google';
  static const String loginWithEmail = 'Login with Email';
  static const String noInternetMessage = 'No internet connection';
  static const String somethingWentWrong = 'Something went wrong';
  static const String orderPlaced = 'Order placed successfully!';
  static const String addedToCart = 'Added to cart';
  static const String removedFromCart = 'Removed from cart';
}
