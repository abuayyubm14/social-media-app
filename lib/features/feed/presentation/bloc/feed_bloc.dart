import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/error/failures.dart';
import 'package:social_media_app/features/feed/domain/repositories/post_repository.dart';
import 'package:social_media_app/features/feed/presentation/bloc/feed_event.dart';
import 'package:social_media_app/features/feed/presentation/bloc/feed_state.dart';

class FeedBloc extends Bloc<FeedEvent, FeedState> {
  final PostRepository _postRepository;
  StreamSubscription? _feedSubscription;

  FeedBloc({required PostRepository postRepository})
    : _postRepository = postRepository,
      super(FeedInitial()) {
    on<LoadFeedEvent>(_onLoadFeed);
    on<LoadUserPostsEvent>(_onLoadUserPosts);
    on<CreatePostEvent>(_onCreatePost);
    on<UpdatePostEvent>(_onUpdatePost);
    on<DeletePostEvent>(_onDeletePost);
    on<LikePostEvent>(_onLikePost);
    on<UnlikePostEvent>(_onUnlikePost);
    on<SearchPostsEvent>(_onSearchPosts);
  }

  Future<void> _onLoadFeed(LoadFeedEvent event, Emitter<FeedState> emit) async {
    try {
      emit(FeedLoading());
      await _feedSubscription?.cancel();
      _feedSubscription = _postRepository.getFeedPosts().listen((posts) {
        add(LoadFeedEvent());
        emit(FeedLoaded(posts));
      });
    } catch (e) {
      emit(FeedError(e.toString()));
    }
  }

  Future<void> _onLoadUserPosts(
    LoadUserPostsEvent event,
    Emitter<FeedState> emit,
  ) async {
    try {
      emit(FeedLoading());
      await _feedSubscription?.cancel();
      _feedSubscription = _postRepository.getUserPosts(event.userId).listen((
        posts,
      ) {
        emit(FeedLoaded(posts));
      });
    } catch (e) {
      emit(FeedError(e.toString()));
    }
  }

  Future<void> _onCreatePost(
    CreatePostEvent event,
    Emitter<FeedState> emit,
  ) async {
    try {
      emit(PostCreating());
      final post = await _postRepository.createPost(
        userId: event.userId,
        content: event.content,
        mediaUrls: event.mediaUrls,
        location: event.location,
      );
      emit(PostCreated(post));
    } on ServerFailure catch (e) {
      emit(FeedError(e.message));
    } catch (e) {
      emit(FeedError(e.toString()));
    }
  }

  Future<void> _onUpdatePost(
    UpdatePostEvent event,
    Emitter<FeedState> emit,
  ) async {
    try {
      await _postRepository.updatePost(
        postId: event.postId,
        content: event.content,
        mediaUrls: event.mediaUrls,
      );
      // Reload feed to show updated post
      add(LoadFeedEvent());
    } on ServerFailure catch (e) {
      emit(FeedError(e.message));
    } catch (e) {
      emit(FeedError(e.toString()));
    }
  }

  Future<void> _onDeletePost(
    DeletePostEvent event,
    Emitter<FeedState> emit,
  ) async {
    try {
      await _postRepository.deletePost(event.postId);
      emit(PostDeleted(event.postId));
    } on ServerFailure catch (e) {
      emit(FeedError(e.message));
    } catch (e) {
      emit(FeedError(e.toString()));
    }
  }

  Future<void> _onLikePost(LikePostEvent event, Emitter<FeedState> emit) async {
    try {
      await _postRepository.likePost(
        postId: event.postId,
        userId: event.userId,
      );
    } on ServerFailure catch (e) {
      emit(FeedError(e.message));
    } catch (e) {
      emit(FeedError(e.toString()));
    }
  }

  Future<void> _onUnlikePost(
    UnlikePostEvent event,
    Emitter<FeedState> emit,
  ) async {
    try {
      await _postRepository.unlikePost(
        postId: event.postId,
        userId: event.userId,
      );
    } on ServerFailure catch (e) {
      emit(FeedError(e.message));
    } catch (e) {
      emit(FeedError(e.toString()));
    }
  }

  Future<void> _onSearchPosts(
    SearchPostsEvent event,
    Emitter<FeedState> emit,
  ) async {
    try {
      emit(FeedLoading());
      final posts = await _postRepository.searchPosts(event.query);
      emit(FeedLoaded(posts));
    } on ServerFailure catch (e) {
      emit(FeedError(e.message));
    } catch (e) {
      emit(FeedError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _feedSubscription?.cancel();
    return super.close();
  }
}
