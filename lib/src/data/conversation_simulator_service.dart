import '../models/chat_message.dart';

class ConversationSimulatorService {
  String generatePeerReply({
    required String contactName,
    required String lastUserText,
    required List<ChatMessage> history,
    bool proactive = false,
    int seed = 0,
  }) {
    final String text = lastUserText.trim();
    final String lastContext = _lastMeaningfulMessage(history);
    final bool en = _preferEnglish(text);

    if (proactive || text.isEmpty) {
      return _proactive(contactName, seed, lastContext, en);
    }

    if (_containsAny(text, <String>['你好', 'hello', 'hi', 'hey', '在吗'])) {
      return en
          ? 'I am here. ${_tone(contactName, true)}. What should we lock first?'
          : '我在，${_tone(contactName, false)}，你这边现在最想先定哪一件事？';
    }
    if (_containsAny(text, <String>['预算', '价格', '多少钱', 'budget', 'price'])) {
      return en
          ? 'Sure. I will give one plan by budget, plus two backup ranges.'
          : '可以，我先按预算做一版建议，再给你两个备选档位。';
    }
    if (_containsAny(
      text,
      <String>['周末', '安排', '计划', 'weekend', 'plan', 'schedule'],
    )) {
      return en
          ? 'Let us lock time blocks first, then set priorities to avoid late changes.'
          : '那我们按“先确定时间块，再排优先级”来，避免临时变更。';
    }
    if (_containsAny(text, <String>['问题', 'bug', '报错', 'error', 'issue'])) {
      return en
          ? 'Got it. Share repro steps and expected result, I will debug step by step.'
          : '收到，你先给我复现步骤和预期结果，我按步骤帮你排查。';
    }
    if (_containsAny(
      text,
      <String>['推荐', '建议', 'recommend', 'advice', 'suggest'],
    )) {
      return en
          ? 'Sure. I can give one concise option and one safer option, you pick.'
          : '可以，我给你一版简洁建议，再补一版稳妥方案，你选一个。';
    }
    if (lastContext.isNotEmpty) {
      return en
          ? 'You just mentioned "$lastContext". Let us continue from that point.'
          : '我记得你刚提到“$lastContext”，我们就沿着这个点继续。';
    }
    return en
        ? 'Got it. Add one clear goal and I can give a more accurate suggestion.'
        : '收到，我理解你的意思了，你再补一句目标我就能给更准的建议。';
  }

  String _proactive(
    String contactName,
    int seed,
    String lastContext,
    bool en,
  ) {
    final List<String> pool = <String>[
      en
          ? 'I am free now. Want to finalize this in one go?'
          : '我刚空下来，咱们把这件事一次定掉？',
      en
          ? 'I can send a short version first, then expand if needed.'
          : '我先给你一个简版方案，你看要不要展开。',
      en
          ? 'Are you available now? I want to confirm that point.'
          : '你现在方便吗？我想把刚才那个点确认一下。',
      en
          ? 'I can keep this moving, just give me a priority.'
          : '我这边可以继续推进，你给我一个优先级就行。',
    ];
    final String base = pool[seed % pool.length];
    if (lastContext.isNotEmpty) {
      return en
          ? '$base (follow your last point: "$lastContext")'
          : '$base（沿用你刚说的“$lastContext”）';
    }
    return '$base ${_tone(contactName, en)}';
  }

  String _lastMeaningfulMessage(List<ChatMessage> history) {
    for (int i = history.length - 1; i >= 0; i--) {
      final String t = history[i].content.trim();
      if (t.isNotEmpty) {
        return t.length > 18 ? '${t.substring(0, 18)}...' : t;
      }
    }
    return '';
  }

  bool _containsAny(String input, List<String> keys) {
    final String lower = input.toLowerCase();
    return keys.any((String k) => lower.contains(k.toLowerCase()));
  }

  String _tone(String contactName, bool en) {
    switch (contactName) {
      case '产品经理':
        return en
            ? 'Let us narrow scope quickly.'
            : '我们尽量快一点收敛范围';
      case '测试同学':
        return en ? 'I will prioritize reproducible cases.' : '我会按可复现优先处理';
      case '小张':
        return en ? 'I prefer direct conclusions.' : '我偏向直接给结论';
      case 'Mark':
        return en ? 'Let us keep it simple.' : '我们先保持简单。';
      default:
        return en ? 'We should prioritize execution.' : '我们就按可执行优先';
    }
  }

  bool _preferEnglish(String input) {
    if (input.isEmpty) return false;
    final bool hasCjk = RegExp(r'[\u4e00-\u9fff]').hasMatch(input);
    final bool hasLatin = RegExp(r'[A-Za-z]').hasMatch(input);
    return hasLatin && !hasCjk;
  }
}
