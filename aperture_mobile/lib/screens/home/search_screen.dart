import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/search_provider.dart';
import '../../utils/media_url.dart';
import 'profile_screen.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SearchProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 74),
        child: Column(
          children: [
            TextField(
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Search usernames or names...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: provider.onQueryChanged,
            ),
            const SizedBox(height: 16),
            if (provider.loading) const LinearProgressIndicator(),
            if (provider.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(provider.error!, style: const TextStyle(color: Color(0xFFF85149))),
              ),
            Expanded(
              child: provider.query.trim().isEmpty
                  ? const Center(
                      child: Text(
                        'Type a name to search users',
                        style: TextStyle(color: Color(0xFF8B949E)),
                      ),
                    )
                  : provider.results.isEmpty && !provider.loading
                      ? const Center(
                          child: Text('No users found.', style: TextStyle(color: Color(0xFF8B949E))),
                        )
                      : ListView.separated(
                          itemCount: provider.results.length,
                          separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFF222B33)),
                          itemBuilder: (context, i) {
                            final user = provider.results[i];
                            return ListTile(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ProfileScreen(username: user.username, showBack: true),
                                  ),
                                );
                              },
                              leading: CircleAvatar(
                                backgroundImage: user.avatar == null || user.avatar!.isEmpty
                                    ? null
                                    : NetworkImage(mediaUrl(user.avatar)),
                                backgroundColor: const Color(0xFF2A3340),
                              ),
                              title: Text(user.name),
                              subtitle: Text('@${user.username}'),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
