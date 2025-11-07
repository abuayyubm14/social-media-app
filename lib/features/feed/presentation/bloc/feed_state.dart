import 'package:equatable/equatable.dart';
import 'package:social_media_app/features/feed/domain/entities/post_model.dart';

abstract class FeedState extends Equatable {
  const FeedState();

  @override
  List<Object?> get props => [];
}

class FeedInitial extends FeedState {}

class FeedLoading extends FeedState {}

class FeedLoaded extends FeedState {
  final List<PostModel> posts;

  const FeedLoaded(this.posts);

  @override
  List<Object?> get props => [posts];
}

class FeedError extends FeedState {
  final String message;

  const FeedError(this.message);

  @override
  List<Object?> get props => [message];
}

class PostCreating extends FeedState {}

class PostCreated extends FeedState {
  final PostModel post;

  const PostCreated(this.post);

  @override
  List<Object?> get props => [post];
}

class PostDeleted extends FeedState {
  final String postId;

  const PostDeleted(this.postId);

  @override
  List<Object?> get props => [postId];
}

class PostUpdated extends FeedState {
  final PostModel post;

  const PostUpdated(this.post);

  @override
  List<Object?> get props => [post];
}
