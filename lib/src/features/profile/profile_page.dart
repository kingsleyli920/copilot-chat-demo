import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const ListTile(
            leading: CircleAvatar(child: Icon(Icons.person_outline)),
            title: Text('Mark'),
            subtitle: Text('no account'),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: const <Widget>[
                      Icon(Icons.monetization_on_outlined),
                      SizedBox(width: 8),
                      Text(
                        '数据资产',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(child: _assetChip('金币', 0, Colors.amber)),
                      const SizedBox(width: 8),
                      Expanded(child: _assetChip('银币', 0, Colors.grey)),
                      const SizedBox(width: 8),
                      Expanded(child: _assetChip('铜币', 0, Colors.brown)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Demo 展示用，数据价值映射便于后续收益机制扩展。',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: const <Widget>[
                      Icon(Icons.lock_outline),
                      SizedBox(width: 8),
                      Text(
                        '数据主权',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _item('数据归属权', '聊天记录、记忆、消息收藏默认为本地持有，用户可删可改。'),
                  const SizedBox(height: 8),
                  _item('数据使用权', '仅用于本地 Copilot/Autopilot 与 RAG 检索，不做外传。'),
                  const SizedBox(height: 8),
                  _item('数据收益权', '资产表用于展示数据价值映射，便于后续收益机制扩展。'),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const <Widget>[
                  Text(
                    '最小授权',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.chat_bubble_outline),
                    title: Text('聊天数据'),
                    subtitle: Text('用于本地回复建议与自动回复'),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.favorite_border),
                    title: Text('消息收藏'),
                    subtitle: Text('仅用于 RAG 检索，不上传'),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.psychology_outlined),
                    title: Text('记忆条目'),
                    subtitle: Text('仅用于个性化与偏好召回'),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const <Widget>[
                  Text(
                    '加密说明',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '本 Demo 当前使用本地 SQLite + 应用私有目录存储。'
                    '正式版建议接入 Android Keystore 对密钥托管，'
                    '并对关键数据做应用层加密。',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _assetChip(String label, int value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: <Widget>[
          Text('$value', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }

  Widget _item(String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text('• '),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(color: Colors.black87, height: 1.4),
              children: <InlineSpan>[
                TextSpan(
                  text: '$title：',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: desc),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
