import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/app_controller.dart';
import 'chat/chat_page.dart';
import 'contacts/contacts_page.dart';
import 'discover/discover_page.dart';
import 'my_ai/my_ai_page.dart';
import 'profile/profile_page.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppState state = ref.watch(appControllerProvider);
    final AppController ctrl = ref.read(appControllerProvider.notifier);
    final List<Widget> pages = <Widget>[
      const ContactsPage(),
      const ChatPage(),
      const MyAiPage(),
      const DiscoverPage(),
      const ProfilePage(),
    ];
    return Scaffold(
      body: IndexedStack(index: state.currentTab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.currentTab,
        onDestinationSelected: ctrl.setTab,
        destinations: const <NavigationDestination>[
          NavigationDestination(icon: Icon(Icons.book_outlined), label: '通讯录'),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            label: '聊天',
          ),
          NavigationDestination(icon: Icon(Icons.hub_outlined), label: '我的AI'),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            label: '发现',
          ),
          NavigationDestination(icon: Icon(Icons.person_outline), label: '我的'),
        ],
      ),
    );
  }
}
