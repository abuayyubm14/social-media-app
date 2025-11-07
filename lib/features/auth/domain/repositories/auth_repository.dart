import 'package:social_media_app/features/auth/domain/entities/user_model.dart';

abstract class AuthRepository {
  Future<UserModel> signIn({required String email, required String password});

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String username,
  });

  Future<void> signOut();

  Future<void> resetPassword(String email);

  Future<UserModel?> getCurrentUser();

  Future<void> updateUserProfile({
    required String userId,
    String? displayName,
    String? photoUrl,
    String? bio,
  });

  Future<bool> isUsernameAvailable(String username);

  Stream<UserModel?> get userChanges;
}
