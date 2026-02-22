import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_flags.dart';
import '../../models/cold_archive_record.dart';
import '../../models/knowledge_item.dart';
import '../../models/training_dataset.dart';
import '../../state/app_controller.dart';

class MyAiPage extends ConsumerWidget {
  const MyAiPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppState state = ref.watch(appControllerProvider);
    final AppController ctrl = ref.read(appControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('我的AI')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          if (state.error != null) ...<Widget>[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red.shade100),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.error_outline, color: Colors.red),
                  const SizedBox(width: 8),
                  Expanded(child: Text(state.error!)),
                  TextButton(
                    onPressed: ctrl.clearError,
                    child: const Text('知道了'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: <Widget>[
              Expanded(
                child: _CountCard(
                  title: '记忆',
                  count: state.memoryCount,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CountCard(
                  title: '消息',
                  count: state.starredCount,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CountCard(
                  title: '临时记忆',
                  count: state.tempCount,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CountCard(
                  title: '训练数据',
                  count: state.trainingDataCount,
                  color: Colors.purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              final String msg = await ctrl.archiveOldTempToCloudStub();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(msg)),
              );
            },
            icon: const Icon(Icons.cloud_upload_outlined),
            label: const Text('归档超1年临时记忆（云端Stub）'),
          ),
          const SizedBox(height: 8),
          if (AppFlags.showInternalTools && state.demoModeEnabled)
            OutlinedButton.icon(
              onPressed: () async {
                await ctrl.seedOldTempForArchiveTest();
                if (!context.mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('已注入3条超期Temp样本')));
              },
              icon: const Icon(Icons.science_outlined),
              label: const Text('注入超期Temp样本（测试）'),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () async {
              final String? text = await _editText(context, title: '新增记忆');
              if (text != null && text.trim().isNotEmpty) {
                await ctrl.addMemory(text.trim());
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('添加记忆'),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final String msg = await ctrl.generateTodayTrainingDataset();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(msg)));
                  },
                  icon: const Icon(Icons.dataset_outlined),
                  label: const Text('生成训练数据'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final String msg = await ctrl.runTrainingAndCleanup();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(msg)));
                  },
                  icon: const Icon(Icons.play_circle_outline),
                  label: const Text('训练并清理'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    '本地模型',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '状态：${state.localModelStatus}',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    state.localModelPath.isEmpty
                        ? '默认路径待初始化'
                        : state.localModelPath,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '当前模型：${state.selectedModelName.isEmpty ? '未选择' : state.selectedModelName}',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.modelSelectionReason.isEmpty
                        ? '策略：自动选择'
                        : state.modelSelectionReason,
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      const Expanded(child: Text('自动选择模型')),
                      Switch(
                        value: state.modelAutoSelectEnabled,
                        onChanged: (bool v) async {
                          await ctrl.setModelAutoSelectEnabled(v);
                        },
                      ),
                    ],
                  ),
                  if (!state.modelAutoSelectEnabled &&
                      state.availableModelPaths.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: DropdownButtonFormField<String>(
                        initialValue: state.availableModelPaths.contains(
                              state.manualModelPath,
                            )
                            ? state.manualModelPath
                            : state.localModelPath,
                        items: state.availableModelPaths
                            .map(
                              (String p) => DropdownMenuItem<String>(
                                value: p,
                                child: Text(
                                  p.split('/').last,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        decoration: const InputDecoration(
                          labelText: '手动模型',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onChanged: (String? value) async {
                          if (value == null) return;
                          await ctrl.setManualModelPath(value);
                        },
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () async {
                            await ctrl.initializeLocalModel();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ref
                                      .read(appControllerProvider)
                                      .localModelStatus,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.memory_outlined),
                          label: Text(
                            state.localModelEnabled ? '重新初始化' : '初始化模型',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: state.localModelEnabled
                        ? () async {
                            await ctrl.unloadLocalModel();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('已卸载本地模型')),
                            );
                          }
                        : null,
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: const Text('卸载模型'),
                  ),
                  if (AppFlags.showInternalTools) ...<Widget>[
                    const Divider(height: 24),
                    const Text(
                      '演示工具',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        const Expanded(child: Text('演示模式')),
                        Switch(
                          value: state.demoModeEnabled,
                          onChanged: ctrl.toggleDemoMode,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: state.demoModeEnabled
                          ? () async {
                              await ctrl.resetAndSeedDemoData();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('已重置并准备演示数据')),
                              );
                            }
                          : null,
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('一键重置并准备演示数据'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: state.demoModeEnabled
                          ? () async {
                              final String msg =
                                  await ctrl.seedHistoricalReplayData();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(SnackBar(content: Text(msg)));
                            }
                          : null,
                      icon: const Icon(Icons.history_toggle_off),
                      label: const Text('注入历史回放（多会话）'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'RAG 测试',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: () async {
                      final String msg = await ctrl.seedRagTestData();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(msg)));
                    },
                    icon: const Icon(Icons.psychology),
                    label: const Text('清空并注入英文测试数据（小丽）'),
                  ),
                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: () async {
                      final String msg = await ctrl.clearAllData();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(msg)));
                    },
                    icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                    label: const Text('仅清空全部数据'),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await ctrl.seedOldTempForArchiveTest();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('已注入 3 条超1年临时记忆，可点「归档超1年临时记忆」测试'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.schedule, size: 18),
                    label: const Text('注入超1年临时记忆（测试）'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _KnowledgeSection(
            title: '记忆（Memory）',
            items: state.memoryItems,
            onEdit: (KnowledgeItem item) async {
              final String? text = await _editText(
                context,
                title: '编辑记忆',
                initial: item.text,
              );
              if (text != null && text.trim().isNotEmpty) {
                await ctrl.updateKnowledge(item, text.trim());
              }
            },
            onDelete: ctrl.deleteKnowledge,
          ),
          const SizedBox(height: 12),
          _KnowledgeSection(
            title: '消息收藏（Starred）',
            items: state.starredItems,
            onEdit: (KnowledgeItem item) async {
              final String? text = await _editText(
                context,
                title: '编辑收藏消息',
                initial: item.text,
              );
              if (text != null && text.trim().isNotEmpty) {
                await ctrl.updateKnowledge(item, text.trim());
              }
            },
            onDelete: ctrl.deleteKnowledge,
          ),
          const SizedBox(height: 12),
          _KnowledgeSection(
            title: '临时记忆（Temp）',
            items: state.tempItems,
            onEdit: (KnowledgeItem item) async {
              final String? text = await _editText(
                context,
                title: '编辑临时记忆',
                initial: item.text,
              );
              if (text != null && text.trim().isNotEmpty) {
                await ctrl.updateKnowledge(item, text.trim());
              }
            },
            onDelete: ctrl.deleteKnowledge,
          ),
          const SizedBox(height: 12),
          _TrainingSection(
            items: state.trainingDatasets,
            onDelete: ctrl.deleteTrainingDataset,
          ),
          const SizedBox(height: 12),
          _ColdArchiveSection(items: state.coldArchiveRecords),
        ],
      ),
    );
  }

  Future<String?> _editText(
    BuildContext context, {
    required String title,
    String? initial,
  }) async {
    final TextEditingController c = TextEditingController(text: initial);
    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(title),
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
            child: const Text('保存'),
          ),
        ],
      ),
    );
    return result;
  }
}

class _CountCard extends StatelessWidget {
  const _CountCard({
    required this.title,
    required this.count,
    required this.color,
  });

  final String title;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: <Widget>[
          Text(
            '$count',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _KnowledgeSection extends StatelessWidget {
  const _KnowledgeSection({
    required this.title,
    required this.items,
    required this.onEdit,
    required this.onDelete,
  });

  final String title;
  final List<KnowledgeItem> items;
  final Future<void> Function(KnowledgeItem item) onDelete;
  final Future<void> Function(KnowledgeItem item) onEdit;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Text('暂无数据', style: TextStyle(color: Colors.grey.shade600))
            else
              ...items.map(
                (KnowledgeItem item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    item.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(item.type),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => onEdit(item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => onDelete(item),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TrainingSection extends StatelessWidget {
  const _TrainingSection({required this.items, required this.onDelete});

  final List<TrainingDataset> items;
  final Future<String> Function(TrainingDataset item) onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              '训练数据（TrainingData）',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Text('暂无数据', style: TextStyle(color: Colors.grey.shade600))
            else
              ...items.map(
                (TrainingDataset item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('日期 ${item.dateKey}'),
                  subtitle: Text(
                    '状态: ${item.status}\n${item.filePath}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final String msg = await onDelete(item);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(msg)));
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ColdArchiveSection extends StatelessWidget {
  const _ColdArchiveSection({required this.items});

  final List<ColdArchiveRecord> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              '冷存归档记录（Cloud Stub）',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Text('暂无数据', style: TextStyle(color: Colors.grey.shade600))
            else
              ...items.map((ColdArchiveRecord item) {
                final DateTime t = DateTime.fromMillisecondsSinceEpoch(
                  item.archivedAt,
                );
                final String archiveDate =
                    '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
                String contentTime = '';
                if (item.sourceCreatedAt != null) {
                  final int daysAgo = (DateTime.now().millisecondsSinceEpoch -
                          item.sourceCreatedAt!) ~/
                      (24 * 60 * 60 * 1000);
                  contentTime = '  内容: 约${daysAgo}天前';
                }
                final String text = item.text;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    text.substring(0, text.length.clamp(0, 26)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '状态: ${item.cloudStatus}  归档: $archiveDate$contentTime',
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
