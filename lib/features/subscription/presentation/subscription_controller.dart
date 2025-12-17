import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/subscription_service.dart';

part 'subscription_controller.g.dart';

@riverpod
class SubscriptionController extends _$SubscriptionController {
  @override
  FutureOr<bool> build() async {
    return ref.read(subscriptionServiceProvider).isProUser();
  }

  Future<void> upgradeToPro() async {
    state = const AsyncLoading();
    try {
      await ref.read(subscriptionServiceProvider).buyProSubscription();
      // Refresh status
      ref.invalidateSelf();
      await future;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow; // Rethrow so UI can handle the error (e.g. show SnackBar)
    }
  }

  Future<void> downgradeToFree() async {
    state = const AsyncLoading();
    try {
      await ref.read(subscriptionServiceProvider).downgradeToFree();
      // Refresh status
      ref.invalidateSelf();
      await future;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}
