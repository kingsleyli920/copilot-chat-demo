import 'package:flutter/material.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  static const List<_FeedItem> _items = <_FeedItem>[
    _FeedItem(
      author: '产品经理',
      avatar: Icons.work_outline,
      content: '本周需求评审完成，下周可进入开发阶段。感谢各位配合！',
      likes: 12,
      comments: 5,
    ),
    _FeedItem(
      author: '测试同学',
      avatar: Icons.bug_report_outlined,
      content: '回归用例已更新，请开发同学关注新增的兼容性用例。',
      likes: 8,
      comments: 3,
    ),
    _FeedItem(
      author: '小丽',
      avatar: Icons.emoji_events_outlined,
      content: '项目里程碑已锁定，执行优先！大家加油～',
      likes: 24,
      comments: 9,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('发现')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _items.length,
        itemBuilder: (BuildContext context, int index) {
          final _FeedItem item = _items[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(item.avatar, color: Theme.of(context).colorScheme.onPrimaryContainer),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              item.author,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '静态内容 · 演示',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.content,
                    style: const TextStyle(fontSize: 14, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Icon(Icons.favorite_border, size: 18, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text('${item.likes}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      const SizedBox(width: 16),
                      Icon(Icons.chat_bubble_outline, size: 18, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text('${item.comments}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FeedItem {
  const _FeedItem({
    required this.author,
    required this.avatar,
    required this.content,
    required this.likes,
    required this.comments,
  });
  final String author;
  final IconData avatar;
  final String content;
  final int likes;
  final int comments;
}
