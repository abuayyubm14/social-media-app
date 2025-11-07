import 'package:social_media_app/features/auth/domain/entities/user_model.dart';

abstract class ProfileRepository {
  Future<UserModel?> getUser(String userId);

  Future<List<UserModel>> getFollowers(String userId);

  Future<List<UserModel>> getFollowing(String userId);

  Future<void> followUser({required String followerId, required String userId});

  Future<void> unfollowUser({
    required String followerId,
    required String userId,
  });

  Future<List<UserModel>> searchUsers(String query);
}
