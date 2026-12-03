import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import 'activity_screen.dart';
import 'feed_screen.dart';
import 'messages_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final me = context.watch<AuthProvider>().currentUser;

    final tabs = [
      const FeedScreen(),
      const SearchScreen(),
      MessagesScreen(isActive: _index == 2),
      ProfileScreen(username: me?.username),
      const ActivityScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: tabs),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _index,
        onTap: (idx) => setState(() => _index = idx),
      ),
    );
  }
}
