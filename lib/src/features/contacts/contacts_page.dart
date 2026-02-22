import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_controller.dart';

class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  final TextEditingController _search = TextEditingController();

  final List<String> _contacts = <String>['小丽', '小张', '产品经理', '测试同学', 'Mark'];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String keyword = _search.text.trim();
    final List<String> filtered = _contacts
        .where((String e) => keyword.isEmpty || e.contains(keyword))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('通讯录')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            TextField(
              controller: _search,
              decoration: const InputDecoration(
                hintText: '搜索联系人',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: filtered.length,
                separatorBuilder: (BuildContext context, int index) =>
                    const Divider(height: 1),
                itemBuilder: (BuildContext context, int index) {
                  final String name = filtered[index];
                  return Consumer(
                    builder:
                        (BuildContext context, WidgetRef ref, Widget? child) {
                          return ListTile(
                            leading: CircleAvatar(
                              child: Text(
                                name.isEmpty ? '?' : name.substring(0, 1),
                              ),
                            ),
                            title: Text(name),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => ref
                                .read(appControllerProvider.notifier)
                                .openConversation(name),
                          );
                        },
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
