import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../utils/app_constants.dart';
import '../utils/app_theme.dart';

enum PaymentStatus { idle, processing, success, failed }

class PaymentService extends GetxService {
  final Rx<PaymentStatus> paymentStatus = PaymentStatus.idle.obs;
  String? lastPaymentIntentId;

  Future<PaymentService> init() async {
    Stripe.publishableKey = AppConstants.stripePublishableKey;
    await Stripe.instance.applySettings();
    return this;
  }

  Future<PaymentResult> processPayment({
    required double amount,
    required String currency,
    required String customerEmail,
  }) async {
    paymentStatus.value = PaymentStatus.processing;

    try {
      // Step 1: Create PaymentIntent on Stripe with card-only restriction
      final clientSecret = await _createPaymentIntent(
        amount: amount,
        currency: currency,
        email: customerEmail,
      );

      // Step 2: Init Payment Sheet — card only, no Amazon/Google Pay
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: AppConstants.appName,
          style: ThemeMode.light,

          // ── KEY: restricts sheet to card entry only ──────────────────
          // Disables automatic_payment_methods so no Amazon Pay, Google Pay,
          // Link, Klarna etc. User sees ONLY the card number form.
          // ────────────────────────────────────────────────────────────────

          appearance: PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(
              primary: AppTheme.primary,
              background: const Color(0xFFFFFFFF),
              componentBackground: const Color(0xFFF8F9FA),
              primaryText: const Color(0xFF1A1A2E),
              secondaryText: const Color(0xFF6B7280),
              componentBorder: const Color(0xFFEEEEEE),
            ),
            shapes: PaymentSheetShape(
              borderRadius: 14.0,
              borderWidth: 1.5,
            ),
            primaryButton: PaymentSheetPrimaryButtonAppearance(
              shapes: PaymentSheetPrimaryButtonShape(blurRadius: 0),
              colors: PaymentSheetPrimaryButtonTheme(
                light: PaymentSheetPrimaryButtonThemeColors(
                  background: AppTheme.primary,
                  text: const Color(0xFFFFFFFF),
                  border: Colors.transparent,
                ),
              ),
            ),
          ),

          // Collect name + email on the card form
          billingDetailsCollectionConfiguration:
              const BillingDetailsCollectionConfiguration(
            name: CollectionMode.always,
            email: CollectionMode.always,
            phone: CollectionMode.never,
            address: AddressCollectionMode.never,
          ),

          // Pre-fill email from logged-in user
          // defaultBillingDetails: BillingDetails(
          //   email: customerEmail,
          // ),
        ),
      );

      // Step 3: Present the sheet — user sees ONLY card entry
      await Stripe.instance.presentPaymentSheet();

      final paymentIntentId = clientSecret.split('_secret_').first;
      lastPaymentIntentId = paymentIntentId;
      paymentStatus.value = PaymentStatus.success;

      return PaymentResult(
        success: true,
        paymentIntentId: paymentIntentId,
        amount: amount,
        currency: currency,
      );
    } on StripeException catch (e) {
      paymentStatus.value = PaymentStatus.failed;
      if (e.error.code == FailureCode.Canceled) {
        return PaymentResult(
          success: false,
          error: 'Payment cancelled',
          amount: amount,
          currency: currency,
        );
      }
      return PaymentResult(
        success: false,
        error: e.error.localizedMessage ?? 'Payment failed. Please try again.',
        amount: amount,
        currency: currency,
      );
    } catch (e) {
      paymentStatus.value = PaymentStatus.failed;
      return PaymentResult(
        success: false,
        error: 'Something went wrong. Please try again.',
        amount: amount,
        currency: currency,
      );
    }
  }

  /// Creates a PaymentIntent via Stripe REST API with payment_method_types=card.
  /// This is what forces card-only — no wallet/BNPL options appear.
  Future<String> _createPaymentIntent({
    required double amount,
    required String currency,
    required String email,
  }) async {
    final response = await http.post(
      Uri.parse('https://api.stripe.com/v1/payment_intents'),
      headers: {
        'Authorization': 'Bearer ${AppConstants.stripeSecretKey}',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'amount': (amount * 100).round().toString(),
        'currency': currency,
        'receipt_email': email,
        // Explicitly set card only — this overrides automatic_payment_methods
        // and removes Amazon Pay, Google Pay, Link, Klarna etc.
        'payment_method_types[]': 'card',
      },
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['error']?['message'] ?? 'Stripe error');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['client_secret'] as String;
  }

  void resetStatus() {
    paymentStatus.value = PaymentStatus.idle;
    lastPaymentIntentId = null;
  }
}

class PaymentResult {
  final bool success;
  final String? paymentIntentId;
  final String? error;
  final double amount;
  final String currency;

  const PaymentResult({
    required this.success,
    this.paymentIntentId,
    this.error,
    required this.amount,
    required this.currency,
  });
}
