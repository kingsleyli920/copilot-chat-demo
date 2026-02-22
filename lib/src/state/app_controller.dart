import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../data/ai_service.dart';
import '../data/conversation_simulator_service.dart';
import '../data/database_service.dart';
import '../data/local_llm_service.dart';
import '../data/model_selector_service.dart';
import '../models/chat_message.dart';
import '../models/cold_archive_record.dart';
import '../models/knowledge_item.dart';
import '../models/training_dataset.dart';

final NotifierProvider<AppController, AppState> appControllerProvider =
    NotifierProvider<AppController, AppState>(AppController.new);

class AppState {
  const AppState({
    this.currentTab = 2,
    this.currentConversationId = 'c_xiaoli',
    this.currentContactName = '小丽',
    this.demoModeEnabled = false,
    this.localModelEnabled = false,
    this.localModelStatus = '未初始化',
    this.localModelPath = '',
    this.modelAutoSelectEnabled = true,
    this.manualModelPath = '',
    this.availableModelPaths = const <String>[],
    this.selectedModelName = '',
    this.modelSelectionReason = '',
    this.deviceMemoryGb,
    this.lastAiSource = 'local_unavailable',
    this.messages = const <ChatMessage>[],
    this.copilotSuggestions = const <String>[],
    this.copilotLoading = false,
    this.autopilotEnabled = false,
    this.autoEchoEnabled = true,
    this.autoPeerEnabled = false,
    this.pendingAutopilotReply,
    this.pendingAutopilotCountdown,
    this.autopilotLoading = false,
    this.memoryItems = const <KnowledgeItem>[],
    this.starredItems = const <KnowledgeItem>[],
    this.tempItems = const <KnowledgeItem>[],
    this.trainingDatasets = const <TrainingDataset>[],
    this.coldArchiveRecords = const <ColdArchiveRecord>[],
    this.lastArchiveMovedCount = 0,
    this.trainingDataCount = 0,
    this.memoryCount = 0,
    this.starredCount = 0,
    this.tempCount = 0,
    this.ragDebugLines = const <String>[],
    this.error,
  });

  final int currentTab;
  final String currentConversationId;
  final String currentContactName;
  final bool demoModeEnabled;
  final bool localModelEnabled;
  final String localModelStatus;
  final String localModelPath;
  final bool modelAutoSelectEnabled;
  final String manualModelPath;
  final List<String> availableModelPaths;
  final String selectedModelName;
  final String modelSelectionReason;
  final int? deviceMemoryGb;
  final String lastAiSource;
  final List<ChatMessage> messages;
  final List<String> copilotSuggestions;
  final bool copilotLoading;
  final bool autopilotEnabled;
  final bool autoEchoEnabled;
  final bool autoPeerEnabled;
  final String? pendingAutopilotReply;
  final int? pendingAutopilotCountdown;
  final bool autopilotLoading;
  final List<KnowledgeItem> memoryItems;
  final List<KnowledgeItem> starredItems;
  final List<KnowledgeItem> tempItems;
  final List<TrainingDataset> trainingDatasets;
  final List<ColdArchiveRecord> coldArchiveRecords;
  final int lastArchiveMovedCount;
  final int trainingDataCount;
  final int memoryCount;
  final int starredCount;
  final int tempCount;
  final List<String> ragDebugLines;
  final String? error;

  AppState copyWith({
    int? currentTab,
    String? currentConversationId,
    String? currentContactName,
    bool? demoModeEnabled,
    bool? localModelEnabled,
    String? localModelStatus,
    String? localModelPath,
    bool? modelAutoSelectEnabled,
    String? manualModelPath,
    List<String>? availableModelPaths,
    String? selectedModelName,
    String? modelSelectionReason,
    int? deviceMemoryGb,
    String? lastAiSource,
    List<ChatMessage>? messages,
    List<String>? copilotSuggestions,
    bool? copilotLoading,
    bool? autopilotEnabled,
    bool? autoEchoEnabled,
    bool? autoPeerEnabled,
    String? pendingAutopilotReply,
    int? pendingAutopilotCountdown,
    bool? autopilotLoading,
    bool clearAutopilot = false,
    List<KnowledgeItem>? memoryItems,
    List<KnowledgeItem>? starredItems,
    List<KnowledgeItem>? tempItems,
    List<TrainingDataset>? trainingDatasets,
    List<ColdArchiveRecord>? coldArchiveRecords,
    int? lastArchiveMovedCount,
    int? trainingDataCount,
    int? memoryCount,
    int? starredCount,
    int? tempCount,
    List<String>? ragDebugLines,
    String? error,
    bool clearError = false,
  }) {
    return AppState(
      currentTab: currentTab ?? this.currentTab,
      currentConversationId: currentConversationId ?? this.currentConversationId,
      currentContactName: currentContactName ?? this.currentContactName,
      demoModeEnabled: demoModeEnabled ?? this.demoModeEnabled,
      localModelEnabled: localModelEnabled ?? this.localModelEnabled,
      localModelStatus: localModelStatus ?? this.localModelStatus,
      localModelPath: localModelPath ?? this.localModelPath,
      modelAutoSelectEnabled:
          modelAutoSelectEnabled ?? this.modelAutoSelectEnabled,
      manualModelPath: manualModelPath ?? this.manualModelPath,
      availableModelPaths: availableModelPaths ?? this.availableModelPaths,
      selectedModelName: selectedModelName ?? this.selectedModelName,
      modelSelectionReason: modelSelectionReason ?? this.modelSelectionReason,
      deviceMemoryGb: deviceMemoryGb ?? this.deviceMemoryGb,
      lastAiSource: lastAiSource ?? this.lastAiSource,
      messages: messages ?? this.messages,
      copilotSuggestions: copilotSuggestions ?? this.copilotSuggestions,
      copilotLoading: copilotLoading ?? this.copilotLoading,
      autopilotEnabled: autopilotEnabled ?? this.autopilotEnabled,
      autoEchoEnabled: autoEchoEnabled ?? this.autoEchoEnabled,
      autoPeerEnabled: autoPeerEnabled ?? this.autoPeerEnabled,
      pendingAutopilotReply: clearAutopilot
          ? null
          : (pendingAutopilotReply ?? this.pendingAutopilotReply),
      pendingAutopilotCountdown: clearAutopilot
          ? null
          : (pendingAutopilotCountdown ?? this.pendingAutopilotCountdown),
      autopilotLoading: clearAutopilot
          ? false
          : (autopilotLoading ?? this.autopilotLoading),
      memoryItems: memoryItems ?? this.memoryItems,
      starredItems: starredItems ?? this.starredItems,
      tempItems: tempItems ?? this.tempItems,
      trainingDatasets: trainingDatasets ?? this.trainingDatasets,
      coldArchiveRecords: coldArchiveRecords ?? this.coldArchiveRecords,
      lastArchiveMovedCount:
          lastArchiveMovedCount ?? this.lastArchiveMovedCount,
      trainingDataCount: trainingDataCount ?? this.trainingDataCount,
      memoryCount: memoryCount ?? this.memoryCount,
      starredCount: starredCount ?? this.starredCount,
      tempCount: tempCount ?? this.tempCount,
      ragDebugLines: ragDebugLines ?? this.ragDebugLines,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AppController extends Notifier<AppState> {
  final DatabaseService _db = DatabaseService.instance;
  final AIService _ai = AIService();
  final LocalLlmService _localLlm = LocalLlmService();
  final ConversationSimulatorService _simulator = ConversationSimulatorService();
  final ModelSelectorService _selector = ModelSelectorService();
  Timer? _peerTimer;
  Timer? _autopilotTimer;
  int _peerSeed = 0;
  bool _bootstrapped = false;
  Future<void>? _ongoingModelInit;

  @override
  AppState build() {
    ref.onDispose(() {
      _peerTimer?.cancel();
      _autopilotTimer?.cancel();
    });
    if (!_bootstrapped) {
      _bootstrapped = true;
      unawaited(Future<void>.delayed(Duration.zero, bootstrap));
    }
    return const AppState();
  }

  Future<void> bootstrap() async {
    await initializeLocalModel();
    await _loadMessages();
    await _loadKnowledgeSections();
    await _loadTrainingDatasets();
    await _loadColdArchiveRecords();
  }

  void setTab(int index) {
    state = state.copyWith(currentTab: index);
  }

  Future<void> openConversation(String contactName) async {
    final String conversationId = _conversationIdForContact(contactName);
    cancelAutopilot();
    state = state.copyWith(
      currentConversationId: conversationId,
      currentContactName: contactName,
      currentTab: 1,
      copilotSuggestions: <String>[],
    );
    await _loadMessages();
  }

  void toggleDemoMode(bool enabled) {
    state = state.copyWith(demoModeEnabled: enabled);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void clearCopilotSuggestions() {
    state = state.copyWith(copilotSuggestions: <String>[]);
  }

  Future<void> initializeLocalModel() async {
    if (_ongoingModelInit != null) {
      await _ongoingModelInit;
      return;
    }
    _ongoingModelInit = _initializeLocalModelWithRetry();
    try {
      await _ongoingModelInit;
    } finally {
      _ongoingModelInit = null;
    }
  }

  Future<void> loadLocalModel() async {
    await initializeLocalModel();
  }

  Future<void> unloadLocalModel() async {
    await _localLlm.unloadModel();
    state = state.copyWith(
      localModelEnabled: false,
      localModelStatus: _localLlm.status,
      lastAiSource: 'local_unavailable',
      copilotSuggestions: <String>[],
    );
  }

  Future<void> setModelAutoSelectEnabled(bool enabled) async {
    state = state.copyWith(modelAutoSelectEnabled: enabled);
    await initializeLocalModel();
  }

  Future<void> setManualModelPath(String path) async {
    state = state.copyWith(
      manualModelPath: path,
      modelAutoSelectEnabled: false,
    );
    await initializeLocalModel();
  }

  Future<void> sendUserMessage(String text) async {
    final String content = text.trim();
    if (content.isEmpty) return;
    final String conversationId = state.currentConversationId;
    final ChatMessage m = ChatMessage(
      id: _id('m'),
      conversationId: conversationId,
      senderId: 'me',
      role: 'user',
      content: content,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      isStarred: false,
    );
    await _saveMessageAndTemp(m);
    await _loadMessages();
    if (state.autoEchoEnabled) {
      Future<void>.delayed(const Duration(seconds: 1), () async {
        final String reply = await _simulatePeerReply(
          userInput: content,
          proactive: false,
        );
        await receivePeerMessage(reply);
      });
    }
  }

  Future<void> useSuggestion(String text) async {
    await sendUserMessage(text);
    state = state.copyWith(copilotSuggestions: <String>[]);
  }

  Future<void> toggleAutopilot(bool enabled) async {
    state = state.copyWith(autopilotEnabled: enabled);
    if (!enabled) {
      cancelAutopilot();
    }
  }

  void toggleAutoEcho(bool enabled) {
    state = state.copyWith(autoEchoEnabled: enabled);
  }

  void toggleAutoPeer(bool enabled) {
    state = state.copyWith(autoPeerEnabled: enabled);
    if (enabled) {
      _startPeerSimulator();
    } else {
      _peerTimer?.cancel();
      _peerTimer = null;
    }
  }

  Future<void> receivePeerMessage(String text) async {
    final String conversationId = state.currentConversationId;
    final ChatMessage m = ChatMessage(
      id: _id('m'),
      conversationId: conversationId,
      senderId: _peerSenderId(conversationId),
      role: 'peer',
      content: text,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      isStarred: false,
    );
    await _saveMessageAndTemp(m);
    await _loadMessages();
    await _refreshCopilotFor(text);
    if (state.autopilotEnabled) {
      await _startAutopilot(text);
    }
  }

  Future<void> toggleStar(ChatMessage message) async {
    final bool next = !message.isStarred;
    await _db.setMessageStarred(message.id, next);
    if (next) {
      await _db.upsertKnowledgeItem(
        KnowledgeItem(
          id: 'star_${message.id}',
          type: 'starred_message',
          refId: message.id,
          text: message.content,
          embedding: _ai.embed(message.content),
          createdAt: DateTime.now().millisecondsSinceEpoch,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    } else {
      await _db.deleteKnowledgeByRefAndType(message.id, 'starred_message');
    }
    await _loadMessages();
    await _loadKnowledgeSections();
  }

  Future<void> addMemory(String text) async {
    final String content = text.trim();
    if (content.isEmpty) return;
    await _db.upsertKnowledgeItem(
      KnowledgeItem(
        id: _id('mem'),
        type: 'memory',
        refId: null,
        text: content,
        embedding: _ai.embed(content),
        createdAt: DateTime.now().millisecondsSinceEpoch,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    await _loadKnowledgeSections();
  }

  Future<void> seedAcceptanceData() async {
    final List<KnowledgeItem> memoryItems = await _db.listKnowledge(
      type: 'memory',
      onlyRecentTemp: true,
    );
    final bool memoryExists = memoryItems.any(
      (KnowledgeItem item) =>
          _containsAnyPhrase(item.text, <String>['不喜欢日系车', 'do not like japanese', "don't like japanese"]),
    );
    if (!memoryExists) {
      await addMemory("I don't like Japanese cars.");
    }

    final List<KnowledgeItem> starredItems = await _db.listKnowledge(
      type: 'starred_message',
      onlyRecentTemp: true,
    );
    final bool starredExists = starredItems.any(
      (KnowledgeItem item) =>
          _containsAnyPhrase(
            item.text,
            <String>['两个小孩', '后排', 'two kids', 'back seat', 'rear seat'],
          ),
    );

    if (!starredExists) {
      final int now = DateTime.now().millisecondsSinceEpoch;
      final String conversationId = state.currentConversationId;
      final ChatMessage msg = ChatMessage(
        id: _id('m'),
        conversationId: conversationId,
        senderId: 'me',
        role: 'user',
        content: 'I have two kids, so I need a bigger back seat.',
        createdAt: now,
        isStarred: true,
      );
      await _db.upsertMessage(msg);
      await _db.upsertKnowledgeItem(
        KnowledgeItem(
          id: 'star_${msg.id}',
          type: 'starred_message',
          refId: msg.id,
          text: msg.content,
          embedding: _ai.embed(msg.content),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await _db.upsertKnowledgeItem(
        KnowledgeItem(
          id: 'temp_${msg.id}',
          type: 'temp_chat',
          refId: msg.id,
          text: msg.content,
          embedding: _ai.embed(msg.content),
          createdAt: now,
          updatedAt: now,
        ),
      );
    }

    await _loadMessages();
    await _loadKnowledgeSections();
    await _refreshCopilotFor('Please suggest a family car for weekend use.');
  }

  Future<void> updateKnowledge(KnowledgeItem item, String text) async {
    final String content = text.trim();
    if (content.isEmpty) return;
    await _db.updateKnowledgeText(item.id, content);
    await _db.upsertKnowledgeItem(
      item.copyWith(
        text: content,
        embedding: _ai.embed(content),
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    await _loadKnowledgeSections();
    await _loadMessages();
  }

  Future<void> deleteKnowledge(KnowledgeItem item) async {
    await _db.deleteKnowledgeItem(item.id);
    if (item.type == 'starred_message' && item.refId != null) {
      await _db.setMessageStarred(item.refId!, false);
    }
    await _loadKnowledgeSections();
    await _loadMessages();
  }

  Future<String> generateTodayTrainingDataset() async {
    try {
      final List<ChatMessage> allMessages = await _db.listAllMessages();
      if (allMessages.isEmpty) {
        const String msg = '暂无聊天记录，无法生成训练数据';
        state = state.copyWith(error: msg);
        return msg;
      }

      final DateTime now = DateTime.now();
      final String dateKey = _toDateKey(now);
      final Directory root = await getApplicationDocumentsDirectory();
      final Directory trainingDir = Directory('${root.path}/training_data');
      if (!await trainingDir.exists()) {
        await trainingDir.create(recursive: true);
      }
      final String path = '${trainingDir.path}/training_$dateKey.json';
      final File file = File(path);

      final Map<String, List<ChatMessage>> grouped =
          <String, List<ChatMessage>>{};
      for (final ChatMessage m in allMessages) {
        grouped.putIfAbsent(m.conversationId, () => <ChatMessage>[]).add(m);
      }

      final List<Map<String, Object?>> conversations = grouped.entries.map((
        MapEntry<String, List<ChatMessage>> entry,
      ) {
        final List<Map<String, Object?>> samples = entry.value
            .map((ChatMessage m) => <String, Object?>{
                  'id': m.id,
                  'sender_id': m.senderId,
                  'role': m.role,
                  'content': m.content,
                  'created_at': m.createdAt,
                })
            .toList();
        return <String, Object?>{
          'conversation_id': entry.key,
          'contact_name': _contactNameForConversation(entry.key),
          'sample_count': samples.length,
          'samples': samples,
        };
      }).toList();

      final Map<String, Object?> payload = <String, Object?>{
        'date_key': dateKey,
        'conversation_count': conversations.length,
        'sample_count': allMessages.length,
        'conversations': conversations,
      };
      await file.writeAsString(jsonEncode(payload));

      await _db.upsertTrainingDataset(
        TrainingDataset(
          id: 'td_$dateKey',
          dateKey: dateKey,
          filePath: path,
          status: 'pending',
          createdAt: now.millisecondsSinceEpoch,
        ),
      );
      await _loadTrainingDatasets();
      final String msg = '已生成今日训练数据 JSON（${conversations.length} 个会话）';
      state = state.copyWith(clearError: true);
      return msg;
    } catch (e) {
      final String msg = '生成训练数据失败：$e';
      state = state.copyWith(error: msg);
      return msg;
    }
  }

  Future<String> runTrainingAndCleanup() async {
    try {
      final List<TrainingDataset> pending = state.trainingDatasets
          .where((TrainingDataset e) => e.status == 'pending')
          .toList();
      if (pending.isEmpty) {
        const String msg = '暂无待训练数据';
        state = state.copyWith(error: msg);
        return msg;
      }

      for (final TrainingDataset item in pending) {
        await _db.updateTrainingStatus(item.id, 'trained');
        final File file = File(item.filePath);
        if (await file.exists()) {
          await file.delete();
        }
        await _db.updateTrainingStatus(item.id, 'deleted');
      }
      await _loadTrainingDatasets();
      final String msg = '模拟训练完成，已自动清理 ${pending.length} 条';
      state = state.copyWith(clearError: true);
      return msg;
    } catch (e) {
      final String msg = '训练并清理失败：$e';
      state = state.copyWith(error: msg);
      return msg;
    }
  }

  Future<String> deleteTrainingDataset(TrainingDataset item) async {
    try {
      await _db.updateTrainingStatus(item.id, 'deleted');
      final File file = File(item.filePath);
      if (await file.exists()) {
        await file.delete();
      }
      await _loadTrainingDatasets();
      state = state.copyWith(clearError: true);
      return '已删除训练数据 ${item.dateKey}';
    } catch (e) {
      final String msg = '删除训练数据失败：$e';
      state = state.copyWith(error: msg);
      return msg;
    }
  }

  Future<void> resetAndSeedDemoData() async {
    cancelAutopilot();
    _peerTimer?.cancel();
    _peerTimer = null;

    await _db.clearAllDemoData();
    await _seedDemoBaselineData();

    await _loadMessages();
    await _loadKnowledgeSections();
    await _loadTrainingDatasets();
    await _loadColdArchiveRecords();
    await _refreshCopilotFor(
      'Please recommend a family car. I may check cars this weekend.',
    );
  }

  Future<String> seedHistoricalReplayData() async {
    try {
      final int now = DateTime.now().millisecondsSinceEpoch;
      int inserted = 0;
      int starred = 0;
      int oldTemp = 0;

      final List<_ReplayPlan> plans = <_ReplayPlan>[
        _ReplayPlan(
          contactName: '小丽',
          recentTopic: '周末出行',
          oldTopic: '去年看车',
        ),
        _ReplayPlan(
          contactName: '小张',
          recentTopic: '开发排期',
          oldTopic: '历史需求评审',
        ),
        _ReplayPlan(
          contactName: '产品经理',
          recentTopic: '版本需求',
          oldTopic: '旧版复盘',
        ),
        _ReplayPlan(
          contactName: '测试同学',
          recentTopic: '缺陷回归',
          oldTopic: '兼容性问题',
        ),
      ];

      for (final _ReplayPlan plan in plans) {
        final String conversationId = _conversationIdForContact(plan.contactName);
        final String peerId = _peerSenderId(conversationId);
        final List<ChatMessage> recent = <ChatMessage>[
          ChatMessage(
            id: _id('m'),
            conversationId: conversationId,
            senderId: peerId,
            role: 'peer',
            content: '这周我们先把${plan.recentTopic}定一下？',
            createdAt: now - const Duration(days: 9).inMilliseconds,
            isStarred: false,
          ),
          ChatMessage(
            id: _id('m'),
            conversationId: conversationId,
            senderId: 'me',
            role: 'user',
            content: '可以，我更关注执行路径和时间。',
            createdAt: now - const Duration(days: 8).inMilliseconds,
            isStarred: true,
          ),
          ChatMessage(
            id: _id('m'),
            conversationId: conversationId,
            senderId: peerId,
            role: 'peer',
            content: '那我给你两版方案，你选更稳妥的。',
            createdAt: now - const Duration(days: 7).inMilliseconds,
            isStarred: false,
          ),
          ChatMessage(
            id: _id('m'),
            conversationId: conversationId,
            senderId: 'me',
            role: 'user',
            content: '好，先按优先级高的做。',
            createdAt: now - const Duration(days: 6).inMilliseconds,
            isStarred: false,
          ),
        ];
        final List<ChatMessage> old = <ChatMessage>[
          ChatMessage(
            id: _id('m'),
            conversationId: conversationId,
            senderId: peerId,
            role: 'peer',
            content: '去年我们讨论过${plan.oldTopic}，还记得吗？',
            createdAt: now - const Duration(days: 410).inMilliseconds,
            isStarred: false,
          ),
          ChatMessage(
            id: _id('m'),
            conversationId: conversationId,
            senderId: 'me',
            role: 'user',
            content: '记得，当时主要卡在资源协调。',
            createdAt: now - const Duration(days: 409).inMilliseconds,
            isStarred: false,
          ),
        ];

        for (final ChatMessage m in <ChatMessage>[...recent, ...old]) {
          await _db.upsertMessage(m);
          await _db.upsertKnowledgeItem(
            KnowledgeItem(
              id: 'temp_${m.id}',
              type: 'temp_chat',
              refId: m.id,
              text: m.content,
              embedding: _ai.embed(m.content),
              createdAt: m.createdAt,
              updatedAt: m.createdAt,
            ),
          );
          inserted += 1;
          if (m.createdAt <
              DateTime.now()
                  .subtract(const Duration(days: 365))
                  .millisecondsSinceEpoch) {
            oldTemp += 1;
          }
          if (m.isStarred) {
            await _db.upsertKnowledgeItem(
              KnowledgeItem(
                id: 'star_${m.id}',
                type: 'starred_message',
                refId: m.id,
                text: m.content,
                embedding: _ai.embed(m.content),
                createdAt: m.createdAt,
                updatedAt: m.createdAt,
              ),
            );
            starred += 1;
          }
        }
      }

      await _loadMessages();
      await _loadKnowledgeSections();
      final String msg =
          '已注入历史回放：$inserted 条消息（收藏 $starred 条，超1年临时记忆 $oldTemp 条）';
      state = state.copyWith(clearError: true);
      return msg;
    } catch (e) {
      final String msg = '注入历史回放失败：$e';
      state = state.copyWith(error: msg);
      return msg;
    }
  }

  Future<String> clearAllData() async {
    try {
      await _db.clearAllDemoData();
      await _loadMessages();
      await _loadKnowledgeSections();
      await _loadTrainingDatasets();
      await _loadColdArchiveRecords();
      state = state.copyWith(clearError: true);
      return 'All data cleared. Counts: 0/0/0/0.';
    } catch (e) {
      final String msg = 'Clear failed: $e';
      state = state.copyWith(error: msg);
      return msg;
    }
  }

  Future<String> seedRagTestData() async {
    try {
      await _db.clearAllDemoData();
      await _loadMessages();
      await _loadKnowledgeSections();
      await _loadTrainingDatasets();
      await _loadColdArchiveRecords();
      final int now = DateTime.now().millisecondsSinceEpoch;
      final String conversationId = _conversationIdForContact('小丽');
      final String peerId = _peerSenderId(conversationId);

      final List<_RagMsg> ragMessages = <_RagMsg>[
        _RagMsg(peerId, 'Where shall we go this weekend? I want to get out of the city.', 3, false),
        _RagMsg('me', 'Good idea. You said you wanted to see the mountains. Saturday looks nice.', 2, true),
        _RagMsg(peerId, 'Ok, let\'s go Saturday morning. I\'ll bring some snacks.', 1, false),
        _RagMsg(peerId, 'By the way, how\'s the car hunting going?', 14, false),
        _RagMsg('me', 'Budget around 30k USD, want something with more space.', 13, true),
        _RagMsg(peerId, 'I heard you don\'t like Japanese cars. Have you looked at German or American?', 12, false),
        _RagMsg('me', 'Right, no Japanese brands. Prefer better fuel economy.', 11, true),
        _RagMsg(peerId, 'VW Tiguan L and Ford Edge both have good space. Worth a test drive.', 10, false),
        _RagMsg('me', 'Sure, let\'s visit a dealer when we have time.', 9, false),
        _RagMsg(peerId, 'Work is crazy this week. Project is about to launch.', 5, false),
        _RagMsg('me', 'Hang in there! We\'ll go test driving when you\'re done.', 4, true),
        _RagMsg(peerId, 'I am here. We should prioritize execution. What should we lock first?', 0, false),
        _RagMsg('me', 'hello', 0, false),
        _RagMsg(peerId, 'Last year we talked about cars. You said you prefer SUV and more space.', 420, false),
        _RagMsg('me', 'Right, and no Japanese. Better fuel economy.', 419, true),
        _RagMsg(peerId, 'Those models we looked at have dropped in price. Worth checking again.', 418, false),
        _RagMsg('me', 'Yeah, let\'s go when we have a chance.', 417, false),
        _RagMsg(peerId, 'On that trip last year you said you wanted to go further next time.', 415, false),
        _RagMsg('me', 'Right, somewhere with a lake for camping.', 414, false),
      ];

      int inserted = 0;
      int starred = 0;
      int oldCount = 0;
      for (final _RagMsg r in ragMessages) {
        final int ts = now - r.daysAgo * 24 * 60 * 60 * 1000;
        final ChatMessage m = ChatMessage(
          id: _id('m'),
          conversationId: conversationId,
          senderId: r.senderId,
          role: r.senderId == 'me' ? 'user' : 'peer',
          content: r.content,
          createdAt: ts,
          isStarred: r.isStarred,
        );
        await _db.upsertMessage(m);
        await _db.upsertKnowledgeItem(
          KnowledgeItem(
            id: 'temp_${m.id}',
            type: 'temp_chat',
            refId: m.id,
            text: m.content,
            embedding: _ai.embed(m.content),
            createdAt: ts,
            updatedAt: ts,
          ),
        );
        inserted += 1;
        if (r.daysAgo > 365) oldCount += 1;
        if (r.isStarred) {
          await _db.upsertKnowledgeItem(
            KnowledgeItem(
              id: 'star_${m.id}',
              type: 'starred_message',
              refId: m.id,
              text: m.content,
              embedding: _ai.embed(m.content),
              createdAt: ts,
              updatedAt: ts,
            ),
          );
          starred += 1;
        }
      }

      await _loadMessages();
      await _loadKnowledgeSections();

      int archived = 0;
      final int cutoff = DateTime.now()
          .subtract(const Duration(days: 365))
          .millisecondsSinceEpoch;
      final List<KnowledgeItem> oldTemp = await _db.listOldTempKnowledge(cutoff);
      if (oldTemp.isNotEmpty) {
        for (final KnowledgeItem item in oldTemp) {
          await _db.upsertColdArchiveRecord(
            ColdArchiveRecord(
              id: 'cold_${item.id}',
              knowledgeId: item.id,
              text: item.text,
              archivedAt: now,
              cloudStatus: 'uploaded_stub',
              sourceCreatedAt: item.createdAt,
            ),
          );
        }
        await _db.deleteKnowledgeItemsByIds(
          oldTemp.map((KnowledgeItem e) => e.id).toList(),
        );
        archived = oldTemp.length;
        await _loadKnowledgeSections();
        await _loadColdArchiveRecords();
      }

      // 自动加上「不喜欢日本车」记忆，方便直接测 Memory 是否生效
      final List<KnowledgeItem> existingMemory = await _db.listKnowledge(
        type: 'memory',
        onlyRecentTemp: true,
      );
      final bool hasNoJapanese = existingMemory.any(
        (KnowledgeItem item) => _containsAnyPhrase(
          item.text,
          <String>['不喜欢日系车', 'do not like japanese', "don't like japanese"],
        ),
      );
      if (!hasNoJapanese) {
        await addMemory("I don't like Japanese cars.");
        await _loadKnowledgeSections();
      }

      state = state.copyWith(
        currentConversationId: conversationId,
        currentContactName: '小丽',
        clearError: true,
      );
      return 'RAG test ready: $inserted msgs, $starred starred, '
          '$oldCount over 1yr auto-archived($archived). Memory "I don\'t like Japanese cars" added. Chat with Xiaoli to test.';
    } catch (e) {
      final String msg = '准备RAG测试数据失败：$e';
      state = state.copyWith(error: msg);
      return msg;
    }
  }

  Future<String> archiveOldTempToCloudStub() async {
    try {
      final int cutoff = DateTime.now()
          .subtract(const Duration(days: 365))
          .millisecondsSinceEpoch;
      final List<KnowledgeItem> oldTemp = await _db.listOldTempKnowledge(cutoff);
      if (oldTemp.isEmpty) {
        const String msg = '暂无超过1年的临时记忆';
        state = state.copyWith(lastArchiveMovedCount: 0, clearError: true);
        return msg;
      }

        for (final KnowledgeItem item in oldTemp) {
          await _db.upsertColdArchiveRecord(
            ColdArchiveRecord(
              id: 'cold_${item.id}',
              knowledgeId: item.id,
              text: item.text,
              archivedAt: DateTime.now().millisecondsSinceEpoch,
              cloudStatus: 'uploaded_stub',
              sourceCreatedAt: item.createdAt,
            ),
          );
        }

      await _db.deleteKnowledgeItemsByIds(
        oldTemp.map((KnowledgeItem item) => item.id).toList(),
      );
      state = state.copyWith(
        lastArchiveMovedCount: oldTemp.length,
        clearError: true,
      );
      await _loadKnowledgeSections();
      await _loadColdArchiveRecords();
      return '已冷存归档 ${oldTemp.length} 条临时记忆（云端 stub）';
    } catch (e) {
      final String msg = '归档失败：$e';
      state = state.copyWith(error: msg);
      return msg;
    }
  }

  Future<void> seedOldTempForArchiveTest() async {
    final int base = DateTime.now()
        .subtract(const Duration(days: 380))
        .millisecondsSinceEpoch;
    final List<String> samples = <String>[
      'Old chat: planning a summer road trip, need more back-seat room.',
      'Old chat: budget under 200k, SUV preferred.',
      'Old temp memory: low fuel cost and larger space preferred.',
    ];
    for (int i = 0; i < samples.length; i++) {
      final int ts = base + i * 1000;
      final String id = 'temp_seed_${DateTime.now().microsecondsSinceEpoch}_$i';
      await _db.upsertKnowledgeItem(
        KnowledgeItem(
          id: id,
          type: 'temp_chat',
          refId: null,
          text: samples[i],
          embedding: _ai.embed(samples[i]),
          createdAt: ts,
          updatedAt: ts,
        ),
      );
    }
    await _loadKnowledgeSections();
  }

  void cancelAutopilot() {
    _autopilotTimer?.cancel();
    _autopilotTimer = null;
    state = state.copyWith(clearAutopilot: true);
  }

  Future<void> sendAutopilotNow(String text) async {
    cancelAutopilot();
    await _sendAssistantMessage(text);
  }

  Future<void> _saveMessageAndTemp(ChatMessage m) async {
    await _db.upsertMessage(m);
    await _db.upsertKnowledgeItem(
      KnowledgeItem(
        id: 'temp_${m.id}',
        type: 'temp_chat',
        refId: m.id,
        text: m.content,
        embedding: _ai.embed(m.content),
        createdAt: m.createdAt,
        updatedAt: m.createdAt,
      ),
    );
    await _loadKnowledgeCounts();
  }

  Future<void> _sendAssistantMessage(String content) async {
    final String conversationId = state.currentConversationId;
    final ChatMessage msg = ChatMessage(
      id: _id('m'),
      conversationId: conversationId,
      senderId: 'assistant',
      role: 'assistant',
      content: content,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      isStarred: false,
    );
    await _saveMessageAndTemp(msg);
    await _loadMessages();
  }

  Future<void> _refreshCopilotFor(String incomingText) async {
    state = state.copyWith(
      copilotLoading: true,
      copilotSuggestions: <String>[],
    );
    try {
      final List<KnowledgeItem> pool = await _db.listKnowledge(
        onlyRecentTemp: true,
      );
      final List<RetrievedKnowledge> retrieved = _ai.retrieveWithScores(
      incomingText,
      pool,
      topK: 6,
    );
    final List<KnowledgeItem> ctx = retrieved
        .map((RetrievedKnowledge r) => r.item)
        .toList();
    final String prompt = _ai.buildCopilotPrompt(ctx, incomingText, n: 6);
    if (kDebugMode) {
      debugPrint('[Copilot] contact=${state.currentContactName}');
      debugPrint('[Copilot] input="$incomingText"');
      debugPrint('[Copilot] retrieved=${retrieved.length}');
      debugPrint('[Copilot] prompt_len=${prompt.length}');
    }
    final List<String>? localSuggestions = await _localLlm
        .generateSuggestionsFromPrompt(prompt, n: 6, originalInput: incomingText);
    final bool usedLocal =
        localSuggestions != null && localSuggestions.isNotEmpty;
    if (kDebugMode) {
      debugPrint('[Copilot] local_used=$usedLocal');
      debugPrint('[Copilot] raw="${_localLlm.lastRawSuggestions}"');
      debugPrint('[Copilot] parsed=${localSuggestions ?? <String>[]}');
    }
    if (!usedLocal) {
      final List<String> contextFallback =
          _buildContextSuggestions(ctx, incomingText);
      final bool loadedButInvalid = _localLlm.isLoaded;
      final String aiSource = contextFallback.isNotEmpty
          ? 'local_context'
          : (loadedButInvalid ? 'local_invalid' : 'local_unavailable');
      state = state.copyWith(
        copilotLoading: false,
        copilotSuggestions: contextFallback,
        ragDebugLines: _buildRagDebugLines(retrieved),
        localModelEnabled: _localLlm.isLoaded,
        localModelStatus: _localLlm.status,
        lastAiSource: aiSource,
        clearError: contextFallback.isNotEmpty,
        error: contextFallback.isEmpty
            ? (loadedButInvalid
                ? '本地模型已加载，但 Copilot 输出无效（已自动丢弃）'
                : '本地模型未就绪，Copilot 暂不可用')
            : null,
      );
      return;
    }
    state = state.copyWith(
      copilotLoading: false,
      copilotSuggestions: localSuggestions.take(5).toList(),
      ragDebugLines: _buildRagDebugLines(retrieved),
      localModelEnabled: _localLlm.isLoaded,
      localModelStatus: _localLlm.status,
      lastAiSource: 'local',
      clearError: true,
    );
  } finally {
    if (state.copilotLoading) {
      state = state.copyWith(copilotLoading: false);
    }
  }
  }

  List<String> _buildContextSuggestions(
    List<KnowledgeItem> ctx,
    String userInput,
  ) {
    final String inputNorm = userInput.toLowerCase().trim();
    final List<String> out = <String>[];
    for (final KnowledgeItem item in ctx) {
      String snippet = item.text.trim();
      if (snippet.length > 48) snippet = '${snippet.substring(0, 45)}...';
      if (snippet.isEmpty) continue;
      final String snipNorm = snippet.toLowerCase();
      if (snipNorm == inputNorm) continue;
      if (inputNorm.contains(snipNorm) || snipNorm.contains(inputNorm)) {
        continue;
      }
      if (!out.contains(snippet)) out.add(snippet);
      if (out.length >= 3) break;
    }
    return out;
  }

  /// If the model returns Copilot-style JSON (e.g. {"suggestions":["..."]}), extract first suggestion as plain reply.
  static String _normalizeAutopilotReply(String raw) {
    final String s = raw.trim();
    if (s.isEmpty) return s;
    try {
      final Object? decoded = jsonDecode(s);
      if (decoded is Map<String, dynamic>) {
        final dynamic list =
            decoded['suggestions'] ?? decoded['replies'] ?? decoded['options'];
        if (list is List && list.isNotEmpty && list.first is String) {
          return (list.first as String).trim();
        }
      }
    } catch (_) {}
    // Heuristic: extract first string from "suggestions":["..."]
    final RegExpMatch? match =
        RegExp(r'"suggestions"\s*:\s*\[\s*"((?:[^"\\]|\\.)*)"').firstMatch(s);
    if (match != null) {
      return match.group(1)!.replaceAll(r'\"', '"').trim();
    }
    return s;
  }

  /// Format last N messages (excluding the current one) as "User: ...\nAssistant: ..." for dialogue context.
  String _formatRecentConversation() {
    final List<ChatMessage> messages = state.messages;
    if (messages.isEmpty) return '';
    final List<ChatMessage> beforeLast =
        messages.length > 1 ? messages.sublist(0, messages.length - 1) : <ChatMessage>[];
    if (beforeLast.isEmpty) return '';
    const int maxTurns = 10;
    final List<ChatMessage> recent = beforeLast.length > maxTurns
        ? beforeLast.sublist(beforeLast.length - maxTurns)
        : beforeLast;
    return recent
        .map((ChatMessage m) =>
            m.role == 'user' ? 'User: ${m.content}' : 'Assistant: ${m.content}')
        .join('\n');
  }

  /// 用户要「推荐车」时小丽写死回复推荐日本车，便于测 Memory（用户记忆「不喜欢日本车」后再次问推荐应避开日系）。
  static String? _fixedReplyForRecommendCar(String userInput) {
    final String lower = userInput.toLowerCase().trim();
    final bool askCar = lower.contains('recommend') && lower.contains('car') ||
        lower.contains('推荐') && (lower.contains('车') || lower.contains('car'));
    if (!askCar) return null;
    return "How about Toyota Camry or Honda Accord? Both are reliable and fuel-efficient.";
  }

  Future<void> _startAutopilot(String incomingText) async {
    cancelAutopilot();
    state = state.copyWith(autopilotLoading: true);
    try {
      final String? fixedReply = _fixedReplyForRecommendCar(incomingText);
      if (fixedReply != null) {
        state = state.copyWith(
          autopilotLoading: false,
          pendingAutopilotReply: fixedReply,
          pendingAutopilotCountdown: 5,
          ragDebugLines: const <String>['回复: 写死（推荐日本车，供测 Memory）'],
          clearError: true,
        );
        int countdown = 5;
        _autopilotTimer = Timer.periodic(const Duration(seconds: 1), (
          Timer timer,
        ) async {
          countdown -= 1;
          if (countdown <= 0) {
            timer.cancel();
            await _sendAssistantMessage(fixedReply);
            state = state.copyWith(clearAutopilot: true);
            return;
          }
          state = state.copyWith(
            pendingAutopilotReply: fixedReply,
            pendingAutopilotCountdown: countdown,
          );
        });
        return;
      }

      final List<KnowledgeItem> pool = await _db.listKnowledge(
      onlyRecentTemp: true,
    );
      final List<RetrievedKnowledge> retrieved = _ai.retrieveWithScores(
      incomingText,
      pool,
      topK: 6,
    );
      final List<KnowledgeItem> ctx = retrieved
        .map((RetrievedKnowledge r) => r.item)
        .toList();
      final String recentConversation = _formatRecentConversation();
      final String prompt = _ai.buildPrompt(
      ctx,
      incomingText,
      recentConversation: recentConversation,
    );
    if (kDebugMode) {
      debugPrint('[Autopilot] contact=${state.currentContactName}');
      debugPrint('[Autopilot] input="$incomingText"');
      debugPrint('[Autopilot] retrieved=${retrieved.length}');
      debugPrint('[Autopilot] prompt_len=${prompt.length}');
    }
    final String? localReply = await _localLlm.generate(
      prompt,
      maxTokens: 512,
      temperature: 0.5,
      repeatPenalty: 1.3,
      stopSequences: <String>['<|im_end|>', '<|im_start|>'],
    );
    final bool usedLocal = localReply != null && localReply.trim().isNotEmpty;
    if (kDebugMode) {
      debugPrint('[Autopilot] local_used=$usedLocal');
      debugPrint('[Autopilot] raw="${_localLlm.lastRawGeneration}"');
    }
    if (!usedLocal) {
      final bool loadedButInvalid = _localLlm.isLoaded;
      state = state.copyWith(
        autopilotLoading: false,
        clearAutopilot: true,
        ragDebugLines: _buildRagDebugLines(retrieved),
        localModelEnabled: _localLlm.isLoaded,
        localModelStatus: _localLlm.status,
        lastAiSource: loadedButInvalid ? 'local_invalid' : 'local_unavailable',
        error: loadedButInvalid
            ? '本地模型已加载，但 Autopilot 输出无效（已取消发送）'
            : '本地模型未就绪，Autopilot 未发送',
      );
      return;
    }
    String reply = localReply.trim();
    reply = reply
        .replaceAll('<|im_end|>', '')
        .replaceAll('<|im_start|>', '')
        .trim();
    reply = _normalizeAutopilotReply(reply);
    if (reply.isEmpty) {
      state = state.copyWith(autopilotLoading: false);
      return;
    }

    int countdown = 5;
    state = state.copyWith(
      autopilotLoading: false,
      pendingAutopilotReply: reply,
      pendingAutopilotCountdown: countdown,
      ragDebugLines: _buildRagDebugLines(retrieved),
      localModelEnabled: _localLlm.isLoaded,
      localModelStatus: _localLlm.status,
      lastAiSource: 'local',
      clearError: true,
    );

    _autopilotTimer = Timer.periodic(const Duration(seconds: 1), (
      Timer timer,
    ) async {
      countdown -= 1;
      if (countdown <= 0) {
        timer.cancel();
        await _sendAssistantMessage(reply);
        state = state.copyWith(clearAutopilot: true);
        return;
      }
      state = state.copyWith(
        pendingAutopilotReply: reply,
        pendingAutopilotCountdown: countdown,
      );
    });
    } finally {
      if (state.autopilotLoading && state.pendingAutopilotReply == null) {
        state = state.copyWith(autopilotLoading: false);
      }
    }
  }

  void _startPeerSimulator() {
    _peerTimer?.cancel();
    _peerTimer = Timer.periodic(const Duration(seconds: 24), (Timer _) async {
      final String text = await _simulatePeerReply(proactive: true);
      _peerSeed += 1;
      await receivePeerMessage(text);
    });
  }

  Future<String> simulateIncomingMessage() async {
    final String text = await _simulatePeerReply(proactive: true);
    await receivePeerMessage(text);
    return text;
  }

  Future<void> _loadMessages() async {
    final List<ChatMessage> messages = await _db.listMessages(
      state.currentConversationId,
    );
    state = state.copyWith(messages: messages);
  }

  Future<void> _loadKnowledgeCounts() async {
    final int memory = await _db.countKnowledgeByType('memory');
    final int starred = await _db.countKnowledgeByType('starred_message');
    final int temp = await _db.countKnowledgeByType('temp_chat');
    final int training = await _db.countActiveTrainingDatasets();
    state = state.copyWith(
      memoryCount: memory,
      starredCount: starred,
      tempCount: temp,
      trainingDataCount: training,
    );
  }

  Future<void> _loadKnowledgeSections() async {
    await _loadKnowledgeCounts();
    final List<KnowledgeItem> memory = await _db.listKnowledge(
      type: 'memory',
      onlyRecentTemp: true,
    );
    final List<KnowledgeItem> starred = await _db.listKnowledge(
      type: 'starred_message',
      onlyRecentTemp: true,
    );
    final List<KnowledgeItem> temp = await _db.listKnowledge(
      type: 'temp_chat',
      onlyRecentTemp: true,
    );
    state = state.copyWith(
      memoryItems: memory,
      starredItems: starred,
      tempItems: temp,
    );
  }

  String _id(String prefix) {
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
  }

  String _toDateKey(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y$m$d';
  }

  Future<void> _loadTrainingDatasets() async {
    final List<TrainingDataset> datasets = await _db.listTrainingDatasets();
    state = state.copyWith(trainingDatasets: datasets);
    await _loadKnowledgeCounts();
  }

  Future<void> _loadColdArchiveRecords() async {
    final List<ColdArchiveRecord> records = await _db.listColdArchiveRecords(
      limit: 12,
    );
    state = state.copyWith(coldArchiveRecords: records);
  }

  Future<void> _initializeLocalModelWithRetry() async {
    state = state.copyWith(localModelStatus: '初始化中...');
    final String builtinPath = await _localLlm.prepareBuiltinModel();
    if (kDebugMode) {
      debugPrint('[ModelInit] preparedPath=$builtinPath status=${_localLlm.status}');
    }
    final int sep = builtinPath.lastIndexOf('/');
    final String modelsDir = sep > 0 ? builtinPath.substring(0, sep) : '.';
    final ModelSelectionResult selected = await _selector.selectModel(
      modelsDirPath: modelsDir,
      builtinPath: builtinPath,
      autoMode: state.modelAutoSelectEnabled,
      manualPath: state.manualModelPath,
    );
    final String path = selected.selectedPath;

    const int maxAttempts = 3;
    bool loaded = false;
    String latestStatus = _localLlm.status;

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      state = state.copyWith(
        localModelPath: path,
        selectedModelName: selected.selectedName,
        modelSelectionReason: selected.reason,
        availableModelPaths: selected.availablePaths,
        deviceMemoryGb: selected.memoryGb,
        localModelEnabled: false,
        localModelStatus: '初始化中（第 $attempt/$maxAttempts 次）...',
        lastAiSource: 'local_unavailable',
      );
      final bool ok = await _localLlm.loadModel(path: path);
      latestStatus = _localLlm.status;
      if (ok) {
        loaded = true;
        break;
      }
      if (attempt < maxAttempts) {
        await Future<void>.delayed(
          Duration(milliseconds: 700 * attempt),
        );
      }
    }

    state = state.copyWith(
      localModelPath: path,
      selectedModelName: selected.selectedName,
      modelSelectionReason: selected.reason,
      availableModelPaths: selected.availablePaths,
      deviceMemoryGb: selected.memoryGb,
      localModelEnabled: loaded,
      localModelStatus: loaded ? latestStatus : '初始化失败（已重试 $maxAttempts 次）：$latestStatus',
      lastAiSource: loaded ? 'local' : 'local_unavailable',
      error: loaded ? null : '本地模型不可用，请先初始化模型',
      clearError: loaded,
    );
  }

  List<String> _buildRagDebugLines(List<RetrievedKnowledge> retrieved) {
    return retrieved.take(5).map((RetrievedKnowledge r) {
      final String text = r.item.text.length > 20
          ? '${r.item.text.substring(0, 20)}...'
          : r.item.text;
      return '[${r.item.type}] ${r.score.toStringAsFixed(2)} - $text';
    }).toList();
  }

  Future<String> _simulatePeerReply({
    String userInput = '',
    bool proactive = false,
  }) async {
    final List<ChatMessage> history = await _db.listMessages(
      state.currentConversationId,
    );
    return _simulator.generatePeerReply(
      contactName: state.currentContactName,
      lastUserText: userInput,
      history: history.take(12).toList(),
      proactive: proactive,
      seed: _peerSeed,
    );
  }

  String _conversationIdForContact(String contactName) {
    switch (contactName) {
      case '小丽':
        return 'c_xiaoli';
      case '小张':
        return 'c_xiaozhang';
      case '产品经理':
        return 'c_pm';
      case '测试同学':
        return 'c_qa';
      case 'Mark':
        return 'c_mark';
      default:
        return 'c_${contactName.hashCode.abs()}';
    }
  }

  String _peerSenderId(String conversationId) {
    switch (conversationId) {
      case 'c_xiaoli':
        return 'peer_xiaoli';
      case 'c_xiaozhang':
        return 'peer_xiaozhang';
      case 'c_pm':
        return 'peer_pm';
      case 'c_qa':
        return 'peer_qa';
      case 'c_mark':
        return 'peer_mark';
      default:
        return 'peer_generic';
    }
  }

  String _contactNameForConversation(String conversationId) {
    switch (conversationId) {
      case 'c_xiaoli':
        return '小丽';
      case 'c_xiaozhang':
        return '小张';
      case 'c_pm':
        return '产品经理';
      case 'c_qa':
        return '测试同学';
      case 'c_mark':
        return 'Mark';
      default:
        return '未知联系人';
    }
  }

  Future<void> _seedDemoBaselineData() async {
    final int now = DateTime.now().millisecondsSinceEpoch;
    final String conversationId = state.currentConversationId;
    final String peerSenderId = _peerSenderId(conversationId);

    final List<ChatMessage> seedMessages = <ChatMessage>[
      ChatMessage(
        id: _id('m'),
        conversationId: conversationId,
        senderId: peerSenderId,
        role: 'peer',
        content: 'I want to check cars this weekend. Any advice?',
        createdAt: now - 600000,
        isStarred: false,
      ),
      ChatMessage(
        id: _id('m'),
        conversationId: conversationId,
        senderId: 'me',
        role: 'user',
        content: 'I have two kids, so I need a larger back seat.',
        createdAt: now - 540000,
        isStarred: true,
      ),
      ChatMessage(
        id: _id('m'),
        conversationId: conversationId,
        senderId: peerSenderId,
        role: 'peer',
        content: 'Budget is around 200k, what type should we pick?',
        createdAt: now - 480000,
        isStarred: false,
      ),
    ];

    for (final ChatMessage m in seedMessages) {
      await _db.upsertMessage(m);
      await _db.upsertKnowledgeItem(
        KnowledgeItem(
          id: 'temp_${m.id}',
          type: 'temp_chat',
          refId: m.id,
          text: m.content,
          embedding: _ai.embed(m.content),
          createdAt: m.createdAt,
          updatedAt: m.createdAt,
        ),
      );

      if (m.isStarred) {
        await _db.upsertKnowledgeItem(
          KnowledgeItem(
            id: 'star_${m.id}',
            type: 'starred_message',
            refId: m.id,
            text: m.content,
            embedding: _ai.embed(m.content),
            createdAt: m.createdAt,
            updatedAt: m.createdAt,
          ),
        );
      }
    }

    await _db.upsertKnowledgeItem(
      KnowledgeItem(
        id: _id('mem'),
        type: 'memory',
        refId: null,
        text: "I don't like Japanese cars.",
        embedding: _ai.embed("I don't like Japanese cars."),
        createdAt: now - 420000,
        updatedAt: now - 420000,
      ),
    );
  }

  bool _containsAnyPhrase(String input, List<String> phrases) {
    final String lower = input.toLowerCase();
    return phrases.any((String e) => lower.contains(e.toLowerCase()));
  }
}

class _ReplayPlan {
  const _ReplayPlan({
    required this.contactName,
    required this.recentTopic,
    required this.oldTopic,
  });

  final String contactName;
  final String recentTopic;
  final String oldTopic;
}

class _RagMsg {
  const _RagMsg(
    this.senderId,
    this.content,
    this.daysAgo,
    this.isStarred,
  );
  final String senderId;
  final String content;
  final int daysAgo;
  final bool isStarred;
}
