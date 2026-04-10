import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentService {
  final Razorpay _razorpay = Razorpay();
  final String baseUrl = "http://10.109.119.63:8001/api";

  late int _currentOrderId;
  late BuildContext _context;

  PaymentService() {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  // ── STEP 1: Call Django to create Razorpay order ──
  Future<void> startPayment({
    required double amount,
    required int orderId,
    required String userName,
    required BuildContext context,
  }) async {
    _currentOrderId = orderId;
    _context = context;

    final response = await http.post(
      Uri.parse('$baseUrl/orders/create-razorpay-order/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'amount': amount,
        'order_id': orderId,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _openCheckout(
        razorpayOrderId: data['razorpay_order_id'],
        amount: data['amount'],
        keyId: data['key_id'],
        userName: userName,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to initiate payment")),
      );
    }
  }

  // ── STEP 2: Open Razorpay payment sheet ──
  void _openCheckout({
    required String razorpayOrderId,
    required int amount,
    required String keyId,
    required String userName,
  }) {
    final options = {
      'key': keyId,
      'amount': amount,
      'order_id': razorpayOrderId,
      'name': 'Smart Canteen',
      'description': 'Order #$_currentOrderId',
      'prefill': {'name': userName},
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint("Razorpay error: $e");
    }
  }

  // ── STEP 3: Payment success → verify with Django ──
  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    await http.post(
      Uri.parse('$baseUrl/orders/verify-payment/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'razorpay_order_id': response.orderId,
        'razorpay_payment_id': response.paymentId,
        'razorpay_signature': response.signature,
        'order_id': _currentOrderId,
      }),
    );

    ScaffoldMessenger.of(_context).showSnackBar(
      const SnackBar(content: Text("✅ Payment Successful!")),
    );
  }

  // ── STEP 4: Handle errors ──
  void _handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(_context).showSnackBar(
      SnackBar(content: Text("❌ Payment Failed: ${response.message}")),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint("External wallet: ${response.walletName}");
  }

  void dispose() => _razorpay.clear();
}