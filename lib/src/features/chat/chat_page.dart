import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_flags.dart';
import '../../models/chat_message.dart';
import '../../state/app_controller.dart';

class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _lastMessageLength = 0;
  bool _copilotExpanded = false;
  bool _ragExpanded = false;

  @override
  void dispose() {
    _input.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = ref.watch(appControllerProvider);
    final AppController ctrl = ref.read(appControllerProvider.notifier);
    if (state.messages.length != _lastMessageLength) {
      _lastMessageLength = state.messages.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(state.currentContactName),
        actions: <Widget>[
          if (AppFlags.showInternalTools && state.demoModeEnabled)
            IconButton(
              tooltip: '一键准备验收数据',
              onPressed: () async {
                await ctrl.seedAcceptanceData();
                if (!context.mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('验收数据已准备好')));
              },
              icon: const Icon(Icons.auto_fix_high_outlined),
            ),
          Row(
            children: <Widget>[
              if (AppFlags.showInternalTools && state.demoModeEnabled) ...<Widget>[
                const Text('自动来消息'),
                Switch(
                  value: state.autoPeerEnabled,
                  onChanged: ctrl.toggleAutoPeer,
                ),
                const Text('回声'),
                Switch(
                  value: state.autoEchoEnabled,
                  onChanged: ctrl.toggleAutoEcho,
                ),
              ],
              const Text('Autopilot'),
              Switch(
                value: state.autopilotEnabled,
                onChanged: (bool value) => ctrl.toggleAutopilot(value),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: state.messages.length,
              itemBuilder: (BuildContext context, int index) {
                final ChatMessage m = state.messages[index];
                final bool mine = m.role == 'user' || m.role == 'assistant';
                return _MessageBubble(
                  message: m,
                  mine: mine,
                  onToggleStar: () => ctrl.toggleStar(m),
                );
              },
            ),
          ),
          if (state.autopilotLoading && state.pendingAutopilotReply == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.orange.shade700,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '小丽正在思考…',
                      style: TextStyle(
                        color: Colors.orange.shade900,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (state.pendingAutopilotReply != null &&
              state.pendingAutopilotCountdown != null)
            _AutopilotBanner(
              reply: state.pendingAutopilotReply!,
              countdown: state.pendingAutopilotCountdown!,
              onCancel: ctrl.cancelAutopilot,
              onSendNow: () =>
                  ctrl.sendAutopilotNow(state.pendingAutopilotReply!),
              onEdit: () async {
                final String? edited = await _editDraft(
                  context,
                  state.pendingAutopilotReply!,
                );
                if (edited != null && edited.trim().isNotEmpty) {
                  await ctrl.sendAutopilotNow(edited.trim());
                }
              },
            ),
          if ((state.copilotLoading || state.copilotSuggestions.isNotEmpty) &&
              !state.autopilotEnabled)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.indigo.shade100),
                  color: Colors.indigo.shade50.withValues(alpha: 0.2),
                ),
                child: state.copilotLoading
                    ? Row(
                        children: <Widget>[
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.indigo.shade700,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Copilot 生成中…',
                            style: TextStyle(
                              color: Colors.indigo.shade900,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const Text(
                                'Copilot 建议回复',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () {
                                  ctrl.clearCopilotSuggestions();
                                  setState(() {
                                    _copilotExpanded = false;
                                  });
                                },
                                child: const Text('清空'),
                              ),
                            ],
                          ),
                          ...(_copilotExpanded
                                  ? state.copilotSuggestions
                                  : state.copilotSuggestions.take(2))
                              .map(
                                (String s) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size.fromHeight(40),
                                      alignment: Alignment.centerLeft,
                                    ),
                                    onPressed: () => ctrl.useSuggestion(s),
                                    child: Text(
                                      s,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ),
                          if (state.copilotSuggestions.length > 2)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  setState(() {
                                    _copilotExpanded = !_copilotExpanded;
                                  });
                                },
                                child: Text(
                                    _copilotExpanded ? '收起' : '展开更多'),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          if (state.ragDebugLines.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blueGrey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blueGrey.shade100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Text(
                        '最近 RAG 命中',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _aiSourceColor(state.lastAiSource),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _aiSourceLabel(state.lastAiSource),
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _ragExpanded = !_ragExpanded;
                          });
                        },
                        child: Text(_ragExpanded ? '收起' : '展开'),
                      ),
                    ],
                  ),
                  if (_ragExpanded) ...<Widget>[
                    const SizedBox(height: 4),
                    ...state.ragDebugLines.map(
                      (String line) => Text(
                        line,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _input,
                    decoration: const InputDecoration(
                      hintText: '输入消息...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () async {
                    final String text = _input.text.trim();
                    if (text.isEmpty) return;
                    _input.clear();
                    await ctrl.sendUserMessage(text);
                    _scrollToBottom();
                  },
                  child: const Text('发送'),
                ),
                const SizedBox(width: 8),
                if (AppFlags.showInternalTools && state.demoModeEnabled)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.mark_chat_unread_outlined),
                    label: const Text('模拟'),
                    onPressed: () async {
                      final String text = await ctrl.simulateIncomingMessage();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('已注入模拟消息：$text')),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    final double max = _scrollController.position.maxScrollExtent;
    _scrollController.animateTo(
      max,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  Future<String?> _editDraft(BuildContext context, String initial) async {
    final TextEditingController c = TextEditingController(text: initial);
    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('编辑自动回复'),
          content: TextField(
            controller: c,
            maxLines: 4,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, c.text),
              child: const Text('发送'),
            ),
          ],
        );
      },
    );
    return result;
  }

  static Color _aiSourceColor(String source) {
    switch (source) {
      case 'local':
        return Colors.green.shade100;
      case 'local_context':
        return Colors.blue.shade100;
      case 'local_invalid':
        return Colors.amber.shade100;
      default:
        return Colors.orange.shade100;
    }
  }

  static String _aiSourceLabel(String source) {
    switch (source) {
      case 'local':
        return '回复来源: 本地模型';
      case 'local_context':
        return '回复来源: 上下文提取';
      case 'local_invalid':
        return '回复来源: 本地模型（输出异常）';
      default:
        return '回复来源: 本地模型未就绪';
    }
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.mine,
    required this.onToggleStar,
  });

  final ChatMessage message;
  final bool mine;
  final VoidCallback onToggleStar;

  @override
  Widget build(BuildContext context) {
    final Color bg = mine
        ? Theme.of(context).colorScheme.primaryContainer
        : Colors.grey.shade100;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        constraints: const BoxConstraints(maxWidth: 290),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(message.content),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  _roleLabel(message.role),
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onToggleStar,
                  child: Icon(
                    message.isStarred ? Icons.favorite : Icons.favorite_border,
                    size: 16,
                    color: message.isStarred
                        ? Colors.red
                        : Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'peer':
        return '对方';
      case 'assistant':
        return 'AI';
      default:
        return '我';
    }
  }
}

class _AutopilotBanner extends StatelessWidget {
  const _AutopilotBanner({
    required this.reply,
    required this.countdown,
    required this.onCancel,
    required this.onSendNow,
    required this.onEdit,
  });

  final String reply;
  final int countdown;
  final VoidCallback onCancel;
  final VoidCallback onSendNow;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Autopilot 将在 ${countdown}s 后发送'),
          const SizedBox(height: 4),
          Text(reply, maxLines: 3, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              OutlinedButton(onPressed: onCancel, child: const Text('取消')),
              const SizedBox(width: 8),
              OutlinedButton(onPressed: onEdit, child: const Text('编辑')),
              const SizedBox(width: 8),
              FilledButton(onPressed: onSendNow, child: const Text('立即发送')),
            ],
          ),
        ],
      ),
    );
  }
}
