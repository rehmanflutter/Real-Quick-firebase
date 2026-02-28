import 'dart:convert';

import 'package:e_learning/Controller/AuthController/auth_controller.dart';
import 'package:e_learning/Model/UserModel/user_model.dart';
import 'package:e_learning/Model/app_info_model.dart';
import 'package:e_learning/Routes/app_routes.dart';
import 'package:e_learning/core/Service/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;

class PremiumController extends GetxController {
  RxBool premium = false.obs;
  RxBool monthly = true.obs;

  static const String priceMonthly = '19.99';
  static const String priceYearly = '199.99';

  bool isProcessingPayment = false;
  Future<Map<String, dynamic>?> createPaymentIntent(
    String amount,
    String currency,
  ) async {
    try {
      // Calculate amount in cents
      int amountInCents = (double.parse(amount) * 100).toInt();

      Map<String, dynamic> body = {
        'amount': amountInCents.toString(),
        'currency': currency,
        'payment_method_types[]': 'card',
      };

      final secretKey = AppInfoModel.current?.stripeSecretKey;
      if (secretKey == null || secretKey.isEmpty) {
        debugPrint('❌ Stripe secret key not set. Add stripeSecretKey in Firebase appInfo.');
        return null;
      }
      var response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        headers: {
          'Authorization': 'Bearer $secretKey',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint('❌ Error: ${response.body}');
        return null;
      }
    } catch (err) {
      debugPrint('❌ Error creating payment intent: $err');
      return null;
    }
  }

  //////////////////////////////
  ///

  // Make Stripe Payment: monthly = $19.99, yearly = $199.99
  Future<void> makeStripePayment({String? selectedPrice}) async {
    if (isProcessingPayment) return;

    try {
      isProcessingPayment = true;

      // Monthly = $19.99, Yearly = $199.99
      String price = selectedPrice ??
          (monthly.value ? priceMonthly : priceYearly);

      debugPrint('💳 Creating payment intent for \$$price');

      // Step 1: Create Payment Intent
      final paymentIntent = await createPaymentIntent(price, 'USD');

      if (paymentIntent == null) {
        throw Exception('Failed to create payment intent');
      }
      debugPrint('✅ Payment Intent created: ${paymentIntent['id']}');

      // Step 2: Initialize Payment Sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: paymentIntent['client_secret'],
          merchantDisplayName: 'LingoBuzz',
          style: ThemeMode.light,
          billingDetailsCollectionConfiguration:
              const BillingDetailsCollectionConfiguration(
                name: CollectionMode.always,
                email: CollectionMode.always,
              ),
        ),
      );

      debugPrint('✅ Payment sheet initialized');

      // Step 3: Present Payment Sheet
      await Stripe.instance.presentPaymentSheet();

      debugPrint('✅ Payment successful!');

      // Step 4: Update isPremium + subscriptionType (monthly/yearly) in Firebase and local state
      final uid = FirebaseAuth.instance.currentUser?.uid;
      final plan = monthly.value ? UserModel.planMonthly : UserModel.planYearly;
      if (uid != null) {
        await FirestoreService().updatePremiumStatus(uid, true, subscriptionType: plan);
        if (Get.isRegistered<AuthController>()) {
          final auth = Get.find<AuthController>();
          final user = auth.currentUser.value;
          if (user != null) {
            auth.currentUser.value = user.copyWith(isPremium: true, subscriptionType: plan);
          }
        }
      }

      Get.offAllNamed(AppRoutes.bottomAppBarScreen);
      Get.snackbar(
        'Success',
        'Payment successful',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } on StripeException catch (e) {
      debugPrint('❌ Stripe Error: ${e.error.localizedMessage}');
      if (e.error.code != FailureCode.Canceled) {
        Get.snackbar(
          'Payment Failed',
          e.error.localizedMessage ?? 'An error occurred',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('❌ Payment failed: $e');
      Get.snackbar(
        'Error',
        'Payment failed. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isProcessingPayment = false;
    }
  }
}
