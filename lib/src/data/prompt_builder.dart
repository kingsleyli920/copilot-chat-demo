import '../models/knowledge_item.dart';

/// Builds prompts using Qwen2.5 ChatML format:
///   <|im_start|>role\ncontent<|im_end|>
class PromptBuilder {
  const PromptBuilder._();

  static const String _imStart = '<|im_start|>';
  static const String _imEnd = '<|im_end|>';

  /// [recentConversation] Optional: recent turns as "User: ...\nAssistant: ..." so the model sees dialogue context.
  static String buildChatPrompt({
    required List<KnowledgeItem> context,
    required String userInput,
    String recentConversation = '',
  }) {
    final Iterable<String> memory = context
        .where((KnowledgeItem e) => e.type == 'memory')
        .map((KnowledgeItem e) => _clean(e.text));
    final Iterable<String> starred = context
        .where((KnowledgeItem e) => e.type == 'starred_message')
        .map((KnowledgeItem e) => _clean(e.text));
    final Iterable<String> temp = context
        .where((KnowledgeItem e) => e.type == 'temp_chat')
        .map((KnowledgeItem e) => _clean(e.text));
    final String lang = _detectLang(userInput);

    final String system = '''
You are an IM chat assistant. Reply in $lang, matching the user's language.
Keep replies short, conversational, directly sendable. Never fabricate facts.
Use context if relevant; clarify if unsure.

[Memory] ${_joinOrNone(memory)}
[Starred] ${_joinOrNone(starred)}
[Recent] ${_joinOrNone(temp)}''';

    final String userBlock = recentConversation.trim().isEmpty
        ? _clean(userInput)
        : '${recentConversation.trim()}\nUser: ${_clean(userInput)}';

    return '$_imStart system\n$system$_imEnd\n'
        '$_imStart user\n$userBlock$_imEnd\n'
        '$_imStart assistant\n';
  }

  static String buildCopilotPrompt({
    required List<KnowledgeItem> context,
    required String userInput,
    int n = 3,
  }) {
    final List<String> memory = context
        .where((KnowledgeItem e) => e.type == 'memory')
        .map((KnowledgeItem e) => _short(_clean(e.text), 80))
        .take(2)
        .toList();
    final List<String> starred = context
        .where((KnowledgeItem e) => e.type == 'starred_message')
        .map((KnowledgeItem e) => _short(_clean(e.text), 80))
        .take(2)
        .toList();
    final List<String> recent = context
        .where((KnowledgeItem e) => e.type == 'temp_chat')
        .map((KnowledgeItem e) => _short(_clean(e.text), 80))
        .take(3)
        .toList();
    final String lang = _detectLang(userInput);

    final String system =
        'You are an IM quick-reply copilot. '
        'Generate exactly $n SHORT, DIFFERENT reply suggestions in $lang. '
        'Each suggestion must be unique — do NOT repeat. '
        'Output ONLY JSON: {"suggestions":["reply1","reply2","reply3"]}';

    final StringBuffer user = StringBuffer();
    user.writeln('Peer said: ${_clean(userInput)}');
    if (memory.isNotEmpty) user.writeln('Memory: ${memory.join(" | ")}');
    if (starred.isNotEmpty) user.writeln('Starred: ${starred.join(" | ")}');
    if (recent.isNotEmpty) user.writeln('Recent: ${recent.join(" | ")}');
    user.write('Give $n different suggestions in $lang, JSON only:');

    return '$_imStart system\n$system$_imEnd\n'
        '$_imStart user\n$user$_imEnd\n'
        '$_imStart assistant\n';
  }

  static String _detectLang(String text) {
    final int cjk = RegExp(r'[\u4e00-\u9fff]').allMatches(text).length;
    return cjk > text.length * 0.15 ? 'Chinese' : 'English';
  }

  static String _joinOrNone(Iterable<String> lines) {
    final List<String> list = lines.where((String e) => e.isNotEmpty).toList();
    if (list.isEmpty) return '(none)';
    return list.join(' | ');
  }

  static String _clean(String raw) {
    return raw.replaceAll('\r', ' ').trim();
  }

  static String _short(String text, int limit) {
    if (text.length <= limit) return text;
    return '${text.substring(0, limit)}...';
  }
}
