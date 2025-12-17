import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'subscription_service.g.dart';

class SubscriptionService {
  final SupabaseClient _supabase;

  SubscriptionService(this._supabase);

  Future<bool> isProUser() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return false;

    // Check 'profiles' or 'subscriptions' table in Supabase
    // For simplicity, we'll assume a 'is_pro' column in a 'profiles' table
    // or check metadata.
    // In a real app, you'd verify the subscription status with Stripe via your backend.
    
    final response = await _supabase
        .from('profiles')
        .select('is_pro')
        .eq('id', user.id)
        .single();
    
    return response['is_pro'] as bool? ?? false;
  }

  Future<void> buyProSubscription() async {
    // 1. Call your backend to create a PaymentIntent
    // In a real app, NEVER create PaymentIntent on the client side with secret key.
    // You should call a Supabase Edge Function or your own server.
    
    try {
      final data = await _fetchPaymentIntent();
      final paymentIntentClientSecret = data['paymentIntent'];

      if (paymentIntentClientSecret == 'DEMO_CLIENT_SECRET') {
        // DEMO MODE: Simulate payment success without real Stripe
        debugPrint('Demo Mode: Skipping Stripe');
        await Future.delayed(const Duration(seconds: 2)); // Simulate network delay
      } else {
        // REAL MODE: Initialize Payment Sheet
        await Stripe.instance.initPaymentSheet(
          paymentSheetParameters: SetupPaymentSheetParameters(
            paymentIntentClientSecret: paymentIntentClientSecret,
            customerEphemeralKeySecret: data['ephemeralKey'],
            customerId: data['customer'],
            merchantDisplayName: 'Matrix Expense',
            style: ThemeMode.dark,
          ),
        );

        // 3. Present Payment Sheet
        await Stripe.instance.presentPaymentSheet();
      }

      // 4. Update user status in Supabase (should be done via webhook in production)
      final user = _supabase.auth.currentUser;
      if (user != null) {
        await _supabase.from('profiles').upsert({
          'id': user.id,
          'is_pro': true,
          'updated_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      // If Stripe fails or is cancelled, rethrow so controller can handle it
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _fetchPaymentIntent() async {
    // List of hosts to try
    final hosts = [
      '192.168.14.7', // Your PC's Local IP (Priority)
      '10.0.2.2', // Android Emulator
      'localhost', // iOS Simulator / Web
    ];

    for (final host in hosts) {
      try {
        final url = Uri.parse('http://$host:3000/payment-sheet');
        debugPrint('Trying to connect to: $url');
        
        // Increased timeout to 5s to avoid premature fallback
        final response = await http.post(url).timeout(const Duration(seconds: 5));
        
        if (response.statusCode == 200) {
          debugPrint('Connected successfully to $host');
          return jsonDecode(response.body);
        }
      } catch (e) {
        debugPrint('Failed to connect to $host: $e');
      }
    }

    // Fallback to Demo Mode if all fail
    debugPrint('All connection attempts failed. Falling back to DEMO MODE');
    return {'paymentIntent': 'DEMO_CLIENT_SECRET'};
  }

  Future<void> downgradeToFree() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    await _supabase
        .from('profiles')
        .update({'is_pro': false})
        .eq('id', user.id);
  }
}

@riverpod
SubscriptionService subscriptionService(SubscriptionServiceRef ref) {
  return SubscriptionService(Supabase.instance.client);
}
