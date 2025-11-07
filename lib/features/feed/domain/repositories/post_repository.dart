import 'package:social_media_app/features/feed/domain/entities/post_model.dart';

abstract class PostRepository {
  Stream<List<PostModel>> getFeedPosts();

  Stream<List<PostModel>> getUserPosts(String userId);

  Future<PostModel> createPost({
    required String userId,
    required String content,
    List<String>? mediaUrls,
    Map<String, dynamic>? location,
  });

  Future<void> updatePost({
    required String postId,
    String? content,
    List<String>? mediaUrls,
  });

  Future<void> deletePost(String postId);

  Future<void> likePost({required String postId, required String userId});

  Future<void> unlikePost({required String postId, required String userId});

  Future<List<PostModel>> searchPosts(String query);
}
