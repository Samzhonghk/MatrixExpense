import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../auth/data/auth_repository.dart';
import '../data/user_repository.dart';
import '../domain/user_profile.dart';

part 'user_controller.g.dart';

@riverpod
class UserController extends _$UserController {
  @override
  FutureOr<UserProfile?> build() async {
    final user = ref.watch(authRepositoryProvider).currentUser;
    if (user == null) return null;
    
    return ref.read(userRepositoryProvider).getProfile(user.id);
  }

  Future<void> updateUsername(String newName) async {
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) return;

    state = const AsyncLoading();
    try {
      await ref.read(userRepositoryProvider).updateProfile(
        userId: user.id,
        username: newName,
      );
      // Refresh state
      ref.invalidateSelf();
      await future;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}
