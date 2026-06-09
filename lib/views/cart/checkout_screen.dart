import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/order_controller.dart';
import '../../services/cart_service.dart';
import '../../utils/app_helpers.dart';
import '../../utils/app_theme.dart';
import '../../widgets/custom_button.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OrderController>();
    final cartService = Get.find<CartService>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Delivery Address
            _SectionTitle(title: '📍 Delivery Address'),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.addressController,
              maxLines: 2,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Enter your full delivery address...',
                filled: true,
                fillColor: AppTheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.primary),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Payment Method
            _SectionTitle(title: '💳 Payment Method'),
            const SizedBox(height: 12),
            Obx(() => Column(
                  children: [
                    _PaymentOption(
                      icon: Icons.credit_card_rounded,
                      title: 'Credit / Debit Card',
                      subtitle: 'Visa, Mastercard, Amex',
                      value: 'card',
                      groupValue: controller.selectedPaymentMethod.value,
                      onChanged: controller.selectPaymentMethod,
                    ),
                    const SizedBox(height: 10),
                    _PaymentOption(
                      icon: Icons.money_rounded,
                      title: 'Cash on Delivery',
                      subtitle: 'Pay when you receive',
                      value: 'cash',
                      groupValue: controller.selectedPaymentMethod.value,
                      onChanged: controller.selectPaymentMethod,
                    ),
                  ],
                )),

            // Stripe Info Notice
            const SizedBox(height: 12),
            Obx(() => controller.selectedPaymentMethod.value == 'card'
                ? Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.info.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppTheme.info.withOpacity(0.25)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lock_rounded,
                            color: AppTheme.info, size: 18),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Secured by Stripe. A payment sheet will appear when you place your order.',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: AppTheme.info,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink()),

            const SizedBox(height: 24),

            // Promo Code
            _SectionTitle(title: '🎟️ Promo Code'),
            const SizedBox(height: 12),
            _PromoCodeField(controller: controller),
            const SizedBox(height: 24),

            // Order Notes
            _SectionTitle(title: '📝 Order Notes (Optional)'),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.notesController,
              maxLines: 2,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Special instructions for the restaurant...',
                filled: true,
                fillColor: AppTheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.primary),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Order Summary
            _SectionTitle(title: '🧾 Order Summary'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Obx(() => Column(
                    children: [
                      ...cartService.cartItems.map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Text(
                                  '${item.quantity}x',
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item.product.name,
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      color: AppTheme.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  AppHelpers.formatCurrency(item.totalPrice),
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          )),
                      const Divider(color: AppTheme.divider),
                      _Row('Subtotal',
                          AppHelpers.formatCurrency(cartService.subtotal)),
                      _Row(
                        'Delivery',
                        cartService.deliveryFee == 0
                            ? 'FREE'
                            : AppHelpers.formatCurrency(
                                cartService.deliveryFee),
                        valueColor: cartService.deliveryFee == 0
                            ? AppTheme.success
                            : null,
                      ),
                      _Row('Tax',
                          AppHelpers.formatCurrency(cartService.tax)),
                      if (controller.promoApplied.value)
                        _Row(
                          'Discount (FIRST20)',
                          '-${AppHelpers.formatCurrency(controller.discount.value)}',
                          valueColor: AppTheme.success,
                        ),
                      const Divider(color: AppTheme.divider),
                      _Row(
                        'Total',
                        AppHelpers.formatCurrency(controller.finalTotal),
                        isTotal: true,
                      ),
                    ],
                  )),
            ),

            const SizedBox(height: 32),

            Obx(() => CustomButton(
                  label: controller.isPlacingOrder.value
                      ? 'Processing...'
                      : 'Place Order — ${AppHelpers.formatCurrency(controller.finalTotal)}',
                  onPressed: controller.placeOrder,
                  isLoading: controller.isPlacingOrder.value,
                  prefixIcon: Icon(Icons.lock_outline_rounded),
                )),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: AppTheme.textPrimary,
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String value;
  final String groupValue;
  final ValueChanged<String> onChanged;

  const _PaymentOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == groupValue;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.divider,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppTheme.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: value,
              groupValue: groupValue,
              onChanged: (v) => onChanged(v!),
              activeColor: AppTheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoCodeField extends StatelessWidget {
  final OrderController controller;

  const _PromoCodeField({required this.controller});

  @override
  Widget build(BuildContext context) {
    final promoController = TextEditingController();

    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: promoController,
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Enter promo code (try FIRST20)',
              filled: true,
              fillColor: AppTheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppTheme.primary),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        ElevatedButton(
          onPressed: () => controller.applyPromoCode(promoController.text),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text('Apply',
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;
  final Color? valueColor;

  const _Row(this.label, this.value, {this.isTotal = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: isTotal ? 16 : 13,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
              color: isTotal ? AppTheme.textPrimary : AppTheme.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: isTotal ? 18 : 13,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
              color: valueColor ?? (isTotal ? AppTheme.primary : AppTheme.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
