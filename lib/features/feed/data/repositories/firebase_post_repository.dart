import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_media_app/core/error/failures.dart';
import 'package:social_media_app/features/feed/domain/entities/post_model.dart';
import 'package:social_media_app/features/feed/domain/repositories/post_repository.dart';

class FirebasePostRepository implements PostRepository {
  final FirebaseFirestore _firestore;

  FirebasePostRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<List<PostModel>> getFeedPosts() {
    return _firestore
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => PostModel.fromFirestore(doc))
              .toList();
        });
  }

  @override
  Stream<List<PostModel>> getUserPosts(String userId) {
    return _firestore
        .collection('posts')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => PostModel.fromFirestore(doc))
              .toList();
        });
  }

  @override
  Future<PostModel> createPost({
    required String userId,
    required String content,
    List<String>? mediaUrls,
    Map<String, dynamic>? location,
  }) async {
    try {
      final post = PostModel(
        id: '',
        userId: userId,
        content: content,
        mediaUrls: mediaUrls ?? [],
        createdAt: DateTime.now(),
        location: location,
      );

      final docRef = await _firestore.collection('posts').add(post.toMap());
      final doc = await docRef.get();

      return PostModel.fromFirestore(doc);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> updatePost({
    required String postId,
    String? content,
    List<String>? mediaUrls,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (content != null) updates['content'] = content;
      if (mediaUrls != null) updates['mediaUrls'] = mediaUrls;

      await _firestore.collection('posts').doc(postId).update(updates);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> deletePost(String postId) async {
    try {
      await _firestore.collection('posts').doc(postId).delete();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> likePost({
    required String postId,
    required String userId,
  }) async {
    try {
      await _firestore.collection('posts').doc(postId).update({
        'likes': FieldValue.arrayUnion([userId]),
      });
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> unlikePost({
    required String postId,
    required String userId,
  }) async {
    try {
      await _firestore.collection('posts').doc(postId).update({
        'likes': FieldValue.arrayRemove([userId]),
      });
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<PostModel>> searchPosts(String query) async {
    try {
      // Basic search implementation - searches content field only
      final snapshot = await _firestore
          .collection('posts')
          .where('content', isGreaterThanOrEqualTo: query)
          .where('content', isLessThan: query + 'z')
          .get();

      return snapshot.docs.map((doc) => PostModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}
