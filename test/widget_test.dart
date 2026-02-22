// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:ai_im_demo/src/data/ai_service.dart';
import 'package:ai_im_demo/src/models/knowledge_item.dart';

void main() {
  test('ai service builds structured prompt with context', () {
    final AIService ai = AIService();
    final List<KnowledgeItem> ctx = <KnowledgeItem>[
      KnowledgeItem(
        id: 'k1',
        type: 'memory',
        refId: null,
        text: '我不喜欢日系车',
        embedding: ai.embed('我不喜欢日系车'),
        createdAt: DateTime.now().millisecondsSinceEpoch,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    ];

    final String prompt = ai.buildPrompt(ctx, '帮我推荐家用车');
    expect(prompt.contains('[Memory]'), isTrue);
    expect(prompt.contains('我不喜欢日系车'), isTrue);
    expect(prompt.contains('帮我推荐家用车'), isTrue);
  });
}
