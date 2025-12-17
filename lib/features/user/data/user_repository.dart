import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/user_profile.dart';

part 'user_repository.g.dart';

class UserRepository {
  final SupabaseClient _supabase;

  UserRepository(this._supabase);

  Future<UserProfile?> getProfile(String userId) async {
    try {
      final data = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      
      if (data == null) return null;
      return UserProfile.fromJson(data);
    } catch (e) {
      // If table doesn't exist or other error, return null
      return null;
    }
  }

  Future<void> updateProfile({
    required String userId,
    String? username,
    String? avatarUrl,
  }) async {
    final updates = {
      'id': userId,
      'updated_at': DateTime.now().toIso8601String(),
      if (username != null) 'username': username,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
    };

    await _supabase.from('profiles').upsert(updates);
  }
}

@riverpod
UserRepository userRepository(UserRepositoryRef ref) {
  return UserRepository(Supabase.instance.client);
}
