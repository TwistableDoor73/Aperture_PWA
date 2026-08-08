import 'package:flutter/material.dart';

import '../models/post_model.dart';
import '../utils/date_formatters.dart';
import '../utils/media_url.dart';

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.onLikeTap,
    this.onUserTap,
  });

  final PostModel post;
  final VoidCallback onLikeTap;
  final VoidCallback? onUserTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      decoration: BoxDecoration(
        color: const Color(0xFF121820),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF222B33)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onUserTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: _safeImageProvider(mediaUrl(post.user?.avatar)),
                    backgroundColor: const Color(0xFF2A3340),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.user?.username ?? 'Unknown user',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          formatPostDate(post.createdAt),
                          style: const TextStyle(fontSize: 12, color: Color(0xFF8B949E)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          AspectRatio(
            aspectRatio: 4 / 5,
            child: Image.network(
              mediaUrl(post.imageUrl),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: const Color(0xFF1C252E),
                alignment: Alignment.center,
                child: const Icon(Icons.broken_image_outlined, color: Color(0xFF8B949E)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ((post.description ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(post.description!),
                  ),
                Row(
                  children: [
                    InkWell(
                      onTap: onLikeTap,
                      child: Row(
                        children: [
                          Icon(
                            post.likedByCurrentUser ? Icons.favorite : Icons.favorite_border,
                            color: post.likedByCurrentUser ? const Color(0xFFF85149) : const Color(0xFF8B949E),
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Text('${post.likesCount}'),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Row(
                      children: [
                        const Icon(Icons.chat_bubble_outline, size: 18, color: Color(0xFF8B949E)),
                        const SizedBox(width: 6),
                        Text(post.commentsCount?.toString() ?? '--'),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ImageProvider? _safeImageProvider(String url) {
    if (url.isEmpty) {
      return null;
    }
    return NetworkImage(url);
  }
}
