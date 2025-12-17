import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'subscription_controller.dart';

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionState = ref.watch(subscriptionControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('UPGRADE CONSTRUCT')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.diamond_outlined,
              size: 80,
              color: Color(0xFF00FF41),
            ),
            const SizedBox(height: 32),
            const Text(
              'UNLOCK FULL POTENTIAL',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00FF41),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '• Unlimited AI Transactions\n• Voice Command Access\n• Advanced Analytics\n• Priority Support',
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
            const Spacer(),
            subscriptionState.when(
              data: (isPro) {
                if (isPro) {
                  return const Center(
                    child: Text(
                      'STATUS: UNLOCKED',
                      style: TextStyle(
                        color: Color(0xFF00FF41),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }
                return ElevatedButton(
                  onPressed: () {
                    ref.read(subscriptionControllerProvider.notifier).upgradeToPro();
                  },
                  child: const Text('UPGRADE - \$4.99/MO'),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Text(
                'ERROR: $e',
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
