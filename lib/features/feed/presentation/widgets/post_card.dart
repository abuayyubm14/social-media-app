import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:social_media_app/core/widgets/user_avatar.dart';
import 'package:social_media_app/features/feed/domain/entities/post_model.dart';

class PostCard extends StatelessWidget {
  final PostModel post;
  final String currentUserId;
  final VoidCallback onLike;
  final VoidCallback? onDelete;

  const PostCard({
    super.key,
    required this.post,
    required this.currentUserId,
    required this.onLike,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          if (post.content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(post.content),
            ),
          if (post.mediaUrls.isNotEmpty) _buildMediaContent(),
          _buildActions(context),
          if (post.likes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                '${post.likes.length} ${post.likes.length == 1 ? 'like' : 'likes'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          if (post.commentCount > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                'View all ${post.commentCount} comments',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Text(
              timeago.format(post.createdAt),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey[500]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return ListTile(
      leading: UserAvatar(
        imageUrl:
            'https://via.placeholder.com/150', // TODO: Use actual user avatar
        size: 40,
      ),
      title: const Text('Username'), // TODO: Use actual username
      subtitle: post.location != null
          ? Row(
              children: [
                const Icon(Icons.location_on, size: 12),
                const SizedBox(width: 4),
                Text(
                  post.location!['name'] as String? ?? 'Unknown location',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            )
          : null,
      trailing: onDelete != null
          ? PopupMenuButton(
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: const [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'delete') {
                  onDelete?.call();
                }
              },
            )
          : null,
    );
  }

  Widget _buildMediaContent() {
    if (post.mediaUrls.isEmpty) return const SizedBox.shrink();

    // For now, just show the first image
    return CachedNetworkImage(
      imageUrl: post.mediaUrls.first,
      fit: BoxFit.cover,
      width: double.infinity,
      placeholder: (context, url) =>
          const Center(child: CircularProgressIndicator()),
      errorWidget: (context, url, error) =>
          const Center(child: Icon(Icons.error)),
    );
  }

  Widget _buildActions(BuildContext context) {
    final isLiked = post.likes.contains(currentUserId);

    return Row(
      children: [
        IconButton(
          icon: Icon(
            isLiked ? Icons.favorite : Icons.favorite_border,
            color: isLiked ? Colors.red : null,
          ),
          onPressed: onLike,
        ),
        IconButton(
          icon: const Icon(Icons.comment_outlined),
          onPressed: () {
            // TODO: Implement comment functionality
          },
        ),
        IconButton(
          icon: const Icon(Icons.share_outlined),
          onPressed: () {
            // TODO: Implement share functionality
          },
        ),
      ],
    );
  }
}
