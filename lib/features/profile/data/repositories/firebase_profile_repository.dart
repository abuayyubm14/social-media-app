import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_media_app/core/error/failures.dart';
import 'package:social_media_app/features/auth/domain/entities/user_model.dart';
import 'package:social_media_app/features/profile/domain/repositories/profile_repository.dart';

class FirebaseProfileRepository implements ProfileRepository {
  final FirebaseFirestore _firestore;

  FirebaseProfileRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<UserModel>> getFollowers(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return [];

      final user = UserModel.fromFirestore(userDoc);
      final followers = await Future.wait(
        user.followers.map((followerId) => getUser(followerId)),
      );

      return followers.whereType<UserModel>().toList();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<UserModel>> getFollowing(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return [];

      final user = UserModel.fromFirestore(userDoc);
      final following = await Future.wait(
        user.following.map((followingId) => getUser(followingId)),
      );

      return following.whereType<UserModel>().toList();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> followUser({
    required String followerId,
    required String userId,
  }) async {
    try {
      final batch = _firestore.batch();

      // Add userId to follower's following list
      final followerRef = _firestore.collection('users').doc(followerId);
      batch.update(followerRef, {
        'following': FieldValue.arrayUnion([userId]),
      });

      // Add followerId to user's followers list
      final userRef = _firestore.collection('users').doc(userId);
      batch.update(userRef, {
        'followers': FieldValue.arrayUnion([followerId]),
      });

      await batch.commit();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> unfollowUser({
    required String followerId,
    required String userId,
  }) async {
    try {
      final batch = _firestore.batch();

      // Remove userId from follower's following list
      final followerRef = _firestore.collection('users').doc(followerId);
      batch.update(followerRef, {
        'following': FieldValue.arrayRemove([userId]),
      });

      // Remove followerId from user's followers list
      final userRef = _firestore.collection('users').doc(userId);
      batch.update(userRef, {
        'followers': FieldValue.arrayRemove([followerId]),
      });

      await batch.commit();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('username', isGreaterThanOrEqualTo: query)
          .where('username', isLessThan: query + 'z')
          .get();

      return querySnapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}
