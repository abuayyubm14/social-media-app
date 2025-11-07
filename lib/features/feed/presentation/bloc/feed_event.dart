import 'package:equatable/equatable.dart';

abstract class FeedEvent extends Equatable {
  const FeedEvent();

  @override
  List<Object?> get props => [];
}

class LoadFeedEvent extends FeedEvent {}

class LoadUserPostsEvent extends FeedEvent {
  final String userId;

  const LoadUserPostsEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class CreatePostEvent extends FeedEvent {
  final String userId;
  final String content;
  final List<String>? mediaUrls;
  final Map<String, dynamic>? location;

  const CreatePostEvent({
    required this.userId,
    required this.content,
    this.mediaUrls,
    this.location,
  });

  @override
  List<Object?> get props => [userId, content, mediaUrls, location];
}

class UpdatePostEvent extends FeedEvent {
  final String postId;
  final String? content;
  final List<String>? mediaUrls;

  const UpdatePostEvent({required this.postId, this.content, this.mediaUrls});

  @override
  List<Object?> get props => [postId, content, mediaUrls];
}

class DeletePostEvent extends FeedEvent {
  final String postId;

  const DeletePostEvent(this.postId);

  @override
  List<Object?> get props => [postId];
}

class LikePostEvent extends FeedEvent {
  final String postId;
  final String userId;

  const LikePostEvent({required this.postId, required this.userId});

  @override
  List<Object?> get props => [postId, userId];
}

class UnlikePostEvent extends FeedEvent {
  final String postId;
  final String userId;

  const UnlikePostEvent({required this.postId, required this.userId});

  @override
  List<Object?> get props => [postId, userId];
}

class SearchPostsEvent extends FeedEvent {
  final String query;

  const SearchPostsEvent(this.query);

  @override
  List<Object?> get props => [query];
}
