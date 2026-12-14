import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../utils/media_url.dart';
import '../../widgets/post_card.dart';
import 'message_conversation_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.username,
    this.showBack = false,
  });

  final String? username;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.read<ProfileProvider>();

    return ChangeNotifierProvider<ProfileProvider>(
      key: ValueKey(username),
      create: (_) {
        final session = profileProvider.createSession();
        if (username != null && username!.isNotEmpty) {
          session.loadProfile(username!);
        }
        return session;
      },
      child: _ProfileScreenContent(username: username, showBack: showBack),
    );
  }
}

class _ProfileScreenContent extends StatefulWidget {
  const _ProfileScreenContent({required this.username, required this.showBack});

  final String? username;
  final bool showBack;

  @override
  State<_ProfileScreenContent> createState() => _ProfileScreenContentState();
}

class _ProfileScreenContentState extends State<_ProfileScreenContent> {
  @override
  void didUpdateWidget(covariant _ProfileScreenContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.username != widget.username &&
        widget.username != null &&
        widget.username!.isNotEmpty) {
      context.read<ProfileProvider>().loadProfile(widget.username!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();
    final me = context.watch<AuthProvider>().currentUser;
    final profile = provider.profile;

    final isOwn = profile != null && me != null && profile.username == me.username;

    return Scaffold(
      appBar: AppBar(
        leading: widget.showBack ? const BackButton() : null,
        title: Text(profile?.username ?? 'Profile'),
        actions: [
          if (isOwn)
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => context.read<AuthProvider>().logout(),
            ),
        ],
      ),
      body: Builder(
        builder: (context) {
          if (widget.username == null || widget.username!.isEmpty) {
            return const Center(
              child: Text('Profile unavailable', style: TextStyle(color: Color(0xFF8B949E))),
            );
          }

          if (provider.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Text(provider.error!, style: const TextStyle(color: Color(0xFFF85149))),
            );
          }

          if (profile == null) {
            return const Center(
              child: Text('Profile not found', style: TextStyle(color: Color(0xFF8B949E))),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadProfile(profile.username),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 80),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundImage: profile.avatar == null || profile.avatar!.isEmpty
                          ? null
                          : NetworkImage(mediaUrl(profile.avatar)),
                      backgroundColor: const Color(0xFF2A3340),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(profile.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                          Text('@${profile.username}', style: const TextStyle(color: Color(0xFF8B949E))),
                          const SizedBox(height: 6),
                          Text(profile.bio?.isNotEmpty == true ? profile.bio! : 'Add a bio'),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 10,
                            runSpacing: 4,
                            children: [
                              Text('${profile.postsCount} posts'),
                              Text('${profile.followersCount} followers'),
                              Text('${profile.followingCount} following'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (!isOwn)
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: provider.toggleFollow,
                        child: Text(profile.isFollowedByAuthUser ? 'Unfollow' : 'Follow'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MessageConversationScreen(
                              user: profile,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                        label: const Text('Message'),
                      ),
                    ],
                  ),
                const Divider(color: Color(0xFF222B33), height: 20),
                if (provider.posts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Center(
                      child: Text('Share your work', style: TextStyle(color: Color(0xFF8B949E))),
                    ),
                  )
                else
                  ...provider.posts.map(
                    (post) => PostCard(
                      post: post,
                      onLikeTap: () => provider.toggleLike(post),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
