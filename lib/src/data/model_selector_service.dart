import 'dart:io';

class ModelSelectionResult {
  const ModelSelectionResult({
    required this.selectedPath,
    required this.selectedName,
    required this.reason,
    required this.availablePaths,
    required this.memoryGb,
  });

  final String selectedPath;
  final String selectedName;
  final String reason;
  final List<String> availablePaths;
  final int? memoryGb;
}

class ModelSelectorService {
  Future<ModelSelectionResult> selectModel({
    required String modelsDirPath,
    required String builtinPath,
    required bool autoMode,
    String? manualPath,
  }) async {
    final int? memoryGb = await _readDeviceMemoryGb();
    final List<FileSystemEntity> entities = Directory(
      modelsDirPath,
    ).existsSync()
        ? Directory(modelsDirPath).listSync()
        : <FileSystemEntity>[];
    final List<String> available = entities
        .whereType<File>()
        .map((File f) => f.path)
        .where((String p) => p.toLowerCase().endsWith('.gguf'))
        .toList()
      ..sort();

    final String fallback = available.contains(builtinPath)
        ? builtinPath
        : (available.isNotEmpty ? available.first : builtinPath);

    if (!autoMode &&
        manualPath != null &&
        manualPath.isNotEmpty &&
        File(manualPath).existsSync()) {
      return ModelSelectionResult(
        selectedPath: manualPath,
        selectedName: _basename(manualPath),
        reason: '手动选择',
        availablePaths: available,
        memoryGb: memoryGb,
      );
    }

    if (available.isEmpty) {
      return ModelSelectionResult(
        selectedPath: builtinPath,
        selectedName: _basename(builtinPath),
        reason: '仅发现内置模型',
        availablePaths: <String>[builtinPath],
        memoryGb: memoryGb,
      );
    }

    final int targetTier = _targetTier(memoryGb);
    final List<String> sorted = <String>[...available]
      ..sort((String a, String b) => _scorePath(b).compareTo(_scorePath(a)));

    String chosen = fallback;
    for (final String path in sorted) {
      if (_tierOfPath(path) <= targetTier) {
        chosen = path;
        break;
      }
    }

    return ModelSelectionResult(
      selectedPath: chosen,
      selectedName: _basename(chosen),
      reason: _reason(autoMode: autoMode, memoryGb: memoryGb, chosen: chosen),
      availablePaths: available,
      memoryGb: memoryGb,
    );
  }

  int _targetTier(int? memoryGb) {
    if (memoryGb == null) return 1;
    if (memoryGb >= 10) return 3;
    if (memoryGb >= 6) return 2;
    return 1;
  }

  int _tierOfPath(String path) {
    final String n = _basename(path).toLowerCase();
    if (n.contains('3b') || n.contains('large') || n.contains('big')) return 3;
    if (n.contains('1.5b') || n.contains('1_5b') || n.contains('medium')) {
      return 2;
    }
    if (n.contains('0.5b') || n.contains('small')) return 1;

    final int mb = _sizeMb(path);
    if (mb >= 1500) return 3;
    if (mb >= 700) return 2;
    return 1;
  }

  int _scorePath(String path) {
    final int tier = _tierOfPath(path);
    final int mb = _sizeMb(path);
    return tier * 10000 + mb;
  }

  int _sizeMb(String path) {
    try {
      return (File(path).lengthSync() / (1024 * 1024)).round();
    } catch (_) {
      return 0;
    }
  }

  String _basename(String path) {
    final int idx = path.lastIndexOf('/');
    if (idx < 0 || idx + 1 >= path.length) return path;
    return path.substring(idx + 1);
  }

  String _reason({
    required bool autoMode,
    required int? memoryGb,
    required String chosen,
  }) {
    if (!autoMode) return '手动模式';
    final String mem = memoryGb == null ? '未知' : '${memoryGb}GB';
    return '自动模式（内存 $mem，选择 ${_basename(chosen)}）';
  }

  Future<int?> _readDeviceMemoryGb() async {
    if (!Platform.isAndroid) return null;
    try {
      final File meminfo = File('/proc/meminfo');
      if (!await meminfo.exists()) return null;
      final List<String> lines = await meminfo.readAsLines();
      final String line = lines.firstWhere(
        (String e) => e.startsWith('MemTotal:'),
        orElse: () => '',
      );
      if (line.isEmpty) return null;
      final RegExpMatch? m = RegExp(r'MemTotal:\s+(\d+)\s+kB').firstMatch(line);
      if (m == null) return null;
      final int kb = int.parse(m.group(1)!);
      return (kb / 1024 / 1024).round();
    } catch (_) {
      return null;
    }
  }
}
