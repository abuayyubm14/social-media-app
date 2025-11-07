import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:social_media_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:social_media_app/features/feed/domain/entities/post_model.dart';
import 'package:social_media_app/features/feed/presentation/bloc/feed_bloc.dart';
import 'package:social_media_app/features/feed/presentation/bloc/feed_event.dart';
import 'package:social_media_app/features/feed/presentation/bloc/feed_state.dart';
import 'package:social_media_app/features/feed/presentation/widgets/post_card.dart';
import 'package:social_media_app/core/widgets/loading_overlay.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<FeedBloc>().add(LoadFeedEvent());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is! Authenticated) {
          return const Center(child: CircularProgressIndicator());
        }

        final currentUser = authState.user;

        return BlocConsumer<FeedBloc, FeedState>(
          listener: (context, state) {
            if (state is FeedError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            return LoadingOverlay(
              isLoading: state is FeedLoading,
              child: RefreshIndicator(
                onRefresh: () async {
                  context.read<FeedBloc>().add(LoadFeedEvent());
                },
                child: _buildFeedContent(state, currentUser.id),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFeedContent(FeedState state, String currentUserId) {
    if (state is FeedLoaded) {
      if (state.posts.isEmpty) {
        return const Center(
          child: Text('No posts yet. Be the first to post something!'),
        );
      }

      return ListView.builder(
        controller: _scrollController,
        itemCount: state.posts.length,
        itemBuilder: (context, index) {
          final post = state.posts[index];
          return PostCard(
            post: post,
            currentUserId: currentUserId,
            onLike: () => _handleLike(post, currentUserId),
            onDelete: post.userId == currentUserId
                ? () => _handleDelete(post.id)
                : null,
          );
        },
      );
    }

    if (state is FeedError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(state.message),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                context.read<FeedBloc>().add(LoadFeedEvent());
              },
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  void _handleLike(PostModel post, String currentUserId) {
    if (post.likes.contains(currentUserId)) {
      context.read<FeedBloc>().add(
        UnlikePostEvent(postId: post.id, userId: currentUserId),
      );
    } else {
      context.read<FeedBloc>().add(
        LikePostEvent(postId: post.id, userId: currentUserId),
      );
    }
  }

  void _handleDelete(String postId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Post'),
        content: const Text('Are you sure you want to delete this post?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<FeedBloc>().add(DeletePostEvent(postId));
              Navigator.of(context).pop();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
