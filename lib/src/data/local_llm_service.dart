import 'dart:io';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_llama/flutter_llama.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

const MethodChannel _assetChannel = MethodChannel('com.example.ai_im_demo/assets');

class LocalLlmService {
  final FlutterLlama _llama = FlutterLlama.instance;

  bool _loaded = false;
  String? _modelPath;
  String _status = '未初始化';
  bool _isLoading = false;
  String _lastRawGeneration = '';
  String _lastRawSuggestions = '';

  bool get isLoaded => _loaded;
  String get status => _status;
  String? get modelPath => _modelPath;
  bool get isLoading => _isLoading;
  String get lastRawGeneration => _lastRawGeneration;
  String get lastRawSuggestions => _lastRawSuggestions;

  Future<String> defaultModelPath() async {
    final Directory root = await getApplicationDocumentsDirectory();
    final Directory modelDir = Directory('${root.path}/models');
    if (!await modelDir.exists()) {
      await modelDir.create(recursive: true);
    }
    return '${modelDir.path}/model.gguf';
  }

  static const List<String> _externalModelPaths = <String>[
    '/data/local/tmp/model.gguf',
    '/sdcard/ai_im_demo/models/model.gguf',
    '/sdcard/Download/model.gguf',
  ];

  Future<String> prepareBuiltinModel({
    String assetPath = 'assets/models/model.gguf',
  }) async {
    final String targetPath = await defaultModelPath();
    _modelPath = targetPath;
    final File target = File(targetPath);
    if (await target.exists()) {
      final int bytes = await target.length();
      if (bytes > 1024 * 1024) {
        _status = '检测到本地模型文件';
        return targetPath;
      }
    }

    for (final String extPath in _externalModelPaths) {
      final File ext = File(extPath);
      if (await ext.exists()) {
        final int bytes = await ext.length();
        if (bytes > 1024 * 1024) {
          _status = '检测到外部模型：$extPath';
          _modelPath = extPath;
          return extPath;
        }
      }
    }

    try {
      // Copy in chunks via platform channel to avoid loading 1GB+ into Dart (NewExternalTypedData limit)
      if (Platform.isAndroid) {
        await _assetChannel.invokeMethod<bool>('copyAssetToFile', <String, dynamic>{
          'assetPath': assetPath,
          'targetPath': targetPath,
        });
      } else {
        final ByteData data = await rootBundle.load(assetPath);
        await target.writeAsBytes(data.buffer.asUint8List(), flush: true);
      }
      _status = '已从内置资源初始化模型';
      return targetPath;
    } catch (_) {
      _status = '未发现模型文件（已检查内置/外部路径）';
      return targetPath;
    }
  }

  Future<bool> loadModel({String? path}) async {
    if (_isLoading) {
      _status = '模型加载中，请稍候';
      return false;
    }
    final String modelPath = path ?? await defaultModelPath();
    _modelPath = modelPath;
    final File f = File(modelPath);
    if (!await f.exists()) {
      _loaded = false;
      _status = '模型文件不存在：$modelPath';
      return false;
    }
    final int bytes = await f.length();
    if (bytes < 1024 * 1024) {
      _loaded = false;
      _status = '模型文件异常（体积过小，疑似无效）：$modelPath';
      return false;
    }

    _isLoading = true;
    _status = '加载中...(${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB)';
    try {
      // Try GPU-compatible mode first, then fallback to strict CPU mode.
      final LlamaConfig gpuPreferred = LlamaConfig(
        modelPath: modelPath,
        nThreads: 4,
        nGpuLayers: 32,
        contextSize: 4096,
        batchSize: 512,
        useGpu: true,
        verbose: false,
      );
      final bool gpuOk = await _llama.loadModel(gpuPreferred);
      if (gpuOk) {
        _loaded = true;
        _status = '已加载本地模型（GPU优先）';
        return true;
      }

      final LlamaConfig cpuFallback = LlamaConfig(
        modelPath: modelPath,
        nThreads: 4,
        nGpuLayers: 0,
        contextSize: 4096,
        batchSize: 512,
        useGpu: false,
        verbose: false,
      );
      final bool cpuOk = await _llama.loadModel(cpuFallback);
      _loaded = cpuOk;
      _status = cpuOk ? '已加载本地模型（CPU回退）' : '模型加载失败（GPU/CPU均失败）';
      return cpuOk;
    } catch (e) {
      _loaded = false;
      _status = '模型加载异常: $e';
      return false;
    } finally {
      _isLoading = false;
    }
  }

  Future<void> unloadModel() async {
    try {
      await _llama.unloadModel();
    } catch (_) {
      // Ignore unload errors.
    }
    _loaded = false;
    _status = '已卸载';
  }

  Future<String?> generate(
    String prompt, {
    int maxTokens = 512,
    double temperature = 0.7,
    double topP = 0.9,
    int topK = 40,
    double repeatPenalty = 1.1,
    List<String> stopSequences = const <String>[],
  }) async {
    if (!_loaded) return null;
    try {
      final GenerationParams params = GenerationParams(
        prompt: prompt,
        temperature: temperature,
        topP: topP,
        topK: topK,
        maxTokens: maxTokens,
        repeatPenalty: repeatPenalty,
        stopSequences: stopSequences,
      );
      final dynamic response = await _llama.generate(params);
      final String text = response.text.trim();
      _lastRawGeneration = text;
      if (text.isEmpty) return null;
      return text;
    } catch (e) {
      _status = '推理异常: $e';
      return null;
    }
  }

  Future<List<String>?> generateSuggestionsFromPrompt(
    String prompt, {
    int n = 6,
    String? originalInput,
  }) async {
    final String? raw = await generate(
      prompt,
      maxTokens: 400,
      temperature: 0.6,
      topP: 0.9,
      topK: 40,
      repeatPenalty: 1.4,
      stopSequences: <String>['<|im_end|>', '<|im_start|>'],
    );
    if (raw == null) return null;
    _lastRawSuggestions = raw;
    if (kDebugMode) {
      debugPrint('[LocalLlmService] raw_suggestions="$raw"');
    }

    final List<String> parsed = _parseSuggestionsFromJson(raw);
    final List<String> heuristic = parsed.isNotEmpty
        ? parsed
        : _parseSuggestionsFromHeuristic(raw);
    final String? inputNorm =
        originalInput != null ? _normalize(originalInput) : null;
    final List<String> deduped = _dedupe(
      heuristic
          .where(_isSuggestionUsable)
          .where((String s) => !_isEcho(s, inputNorm))
          .toList(),
    );
    if (kDebugMode) {
      debugPrint('[LocalLlmService] parsed_count=${parsed.length}');
      debugPrint('[LocalLlmService] heuristic_count=${heuristic.length}');
      debugPrint('[LocalLlmService] parsed_suggestions=$deduped');
    }
    if (deduped.isEmpty && kDebugMode) {
      debugPrint(
        '[LocalLlmService] suggestions_rejected: echo or invalid output',
      );
    }
    if (deduped.isEmpty) return null;
    return deduped.take(n).toList();
  }

  static String _normalize(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[\s\.\?\!,;:]+'), '');

  bool _isEcho(String suggestion, String? inputNorm) {
    if (inputNorm == null || inputNorm.isEmpty) return false;
    final String sNorm = _normalize(suggestion);
    if (sNorm.isEmpty) return true;
    if (sNorm == inputNorm) return true;
    // Only treat as echo when one fully contains the other and shorter is not too long (avoid dropping diverse suggestions that share a phrase)
    if (sNorm.length >= 15 && inputNorm.contains(sNorm)) return true;
    if (inputNorm.length >= 15 && sNorm.contains(inputNorm)) return true;
    // Stricter overlap: require 95% same-position chars so we don't drop suggestions that just share a few words
    final int shorter =
        sNorm.length < inputNorm.length ? sNorm.length : inputNorm.length;
    final int longer =
        sNorm.length > inputNorm.length ? sNorm.length : inputNorm.length;
    if (shorter > 4 && shorter / longer > 0.6) {
      int common = 0;
      for (int i = 0; i < shorter; i++) {
        if (sNorm[i] == inputNorm[i]) common++;
      }
      if (common / shorter > 0.95) return true;
    }
    return false;
  }

  bool _isMetaLine(String line) {
    final String lower = line.toLowerCase();
    final List<RegExp> patterns = <RegExp>[
      RegExp(r'^\s*system\s*[:：]'),
      RegExp(r'^\s*contexts?\s*[:：]'),
      RegExp(r'^\s*contents?\s*[:：]'),
      RegExp(r'^\s*content\s*[:：]'),
      RegExp(r'^\s*user\s*[:：]'),
      RegExp(r'^\s*prompt\s*[:：]?'),
      RegExp(r'^\s*\[(memory|starred|recent)\]\s*$'),
      RegExp(r'^\s*(系统|上下文|用户)\s*[:：]'),
    ];
    if (patterns.any((RegExp p) => p.hasMatch(lower))) {
      return true;
    }
    return lower.contains('do not output system');
  }

  bool _isSuggestionUsable(String line) {
    if (line.isEmpty) return false;
    if (_isMetaLine(line)) return false;
    if (line == '(none)' || line == 'none') return false;
    if (line.length < 2 || line.length > 100) return false;
    final String lower = line.toLowerCase();
    if (lower.startsWith('只输出') || lower.contains('each line must start')) {
      return false;
    }
    if (lower.startsWith('do not include')) {
      return false;
    }
    if (lower.startsWith('here is a response')) {
      return false;
    }
    return true;
  }

  List<String> _parseSuggestionsFromJson(String raw) {
    final Object? direct = _tryDecode(raw);
    final List<String> fromDirect = _extractSuggestions(direct);
    if (fromDirect.isNotEmpty) return fromDirect;

    final RegExpMatch? objectMatch = RegExp(
      r'\{[\s\S]*\}',
      multiLine: true,
    ).firstMatch(raw);
    if (objectMatch != null) {
      final Object? obj = _tryDecode(objectMatch.group(0)!);
      final List<String> fromObj = _extractSuggestions(obj);
      if (fromObj.isNotEmpty) return fromObj;
    }

    final RegExpMatch? arrayMatch = RegExp(
      r'\[[\s\S]*\]',
      multiLine: true,
    ).firstMatch(raw);
    if (arrayMatch != null) {
      final Object? arr = _tryDecode(arrayMatch.group(0)!);
      final List<String> fromArr = _extractSuggestions(arr);
      if (fromArr.isNotEmpty) return fromArr;
    }
    return <String>[];
  }

  Object? _tryDecode(String text) {
    try {
      return jsonDecode(text);
    } catch (_) {
      return null;
    }
  }

  List<String> _extractSuggestions(Object? node) {
    if (node == null) return <String>[];
    if (node is List) {
      return node.whereType<String>().map((String e) => e.trim()).toList();
    }
    if (node is Map<String, dynamic>) {
      final dynamic candidates =
          node['suggestions'] ?? node['replies'] ?? node['options'];
      if (candidates is List) {
        return candidates
            .whereType<String>()
            .map((String e) => e.trim())
            .toList();
      }
    }
    return <String>[];
  }

  List<String> _parseSuggestionsFromHeuristic(String raw) {
    final List<String> lines = raw
        .split('\n')
        .map((String e) => e.trim())
        .where((String e) => e.isNotEmpty)
        .toList();
    final List<String> out = <String>[];
    for (final String line in lines) {
      final String lower = line.toLowerCase();
      if (lower.startsWith('user:') || lower.startsWith('user=')) {
        final int idx = line.contains(':') ? line.indexOf(':') : line.indexOf('=');
        if (idx > -1 && idx + 1 < line.length) {
          final String payload = line.substring(idx + 1);
          final List<String> segs = payload
              .split('|')
              .map((String e) => e.trim())
              .where((String e) => e.isNotEmpty)
              .toList();
          out.addAll(segs);
        }
        continue;
      }
      if (!_isMetaLine(line)) {
        out.add(line);
      }
    }
    return out;
  }

  List<String> _dedupe(List<String> items) {
    final List<String> out = <String>[];
    final Set<String> seenLower = <String>{};
    for (final String e in items) {
      final String key = e.toLowerCase();
      if (seenLower.contains(key)) continue;
      seenLower.add(key);
      out.add(e);
    }
    return out;
  }
}
