import 'dart:math';

import '../models/knowledge_item.dart';
import 'prompt_builder.dart';

class RetrievedKnowledge {
  RetrievedKnowledge({required this.item, required this.score});

  final KnowledgeItem item;
  final double score;
}

class AIService {
  List<double> embed(String text) {
    final List<double> vector = List<double>.filled(24, 0);
    final List<int> codeUnits = text.codeUnits;
    if (codeUnits.isEmpty) return vector;
    for (int i = 0; i < codeUnits.length; i++) {
      final int idx = i % vector.length;
      vector[idx] += ((codeUnits[i] * 31 + i * 17) % 997) / 997.0;
    }
    final double norm = sqrt(
      vector.fold<double>(0.0, (double a, double b) => a + b * b),
    );
    if (norm == 0) return vector;
    return vector.map((double e) => e / norm).toList();
  }

  double cosine(List<double> a, List<double> b) {
    if (a.isEmpty || b.isEmpty || a.length != b.length) return 0;
    double dot = 0;
    double na = 0;
    double nb = 0;
    for (int i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
      na += a[i] * a[i];
      nb += b[i] * b[i];
    }
    if (na == 0 || nb == 0) return 0;
    return dot / (sqrt(na) * sqrt(nb));
  }

  List<RetrievedKnowledge> retrieveWithScores(
    String query,
    List<KnowledgeItem> pool, {
    int topK = 6,
  }) {
    final List<double> q = embed(query);
    final List<RetrievedKnowledge> scored = <RetrievedKnowledge>[];
    for (final KnowledgeItem item in pool) {
      final double base = cosine(q, item.embedding);
      final double weighted = base * _typeWeight(item.type);
      scored.add(RetrievedKnowledge(item: item, score: weighted));
    }
    scored.sort(
      (RetrievedKnowledge a, RetrievedKnowledge b) =>
          b.score.compareTo(a.score),
    );
    return scored.take(topK).toList();
  }

  List<KnowledgeItem> retrieve(
    String query,
    List<KnowledgeItem> pool, {
    int topK = 6,
  }) {
    return retrieveWithScores(
      query,
      pool,
      topK: topK,
    ).map((RetrievedKnowledge e) => e.item).toList();
  }

  String buildPrompt(
    List<KnowledgeItem> ctx,
    String userInput, {
    String recentConversation = '',
  }) {
    return PromptBuilder.buildChatPrompt(
      context: ctx,
      userInput: userInput,
      recentConversation: recentConversation,
    );
  }

  String buildCopilotPrompt(
    List<KnowledgeItem> ctx,
    String userInput, {
    int n = 3,
  }) {
    return PromptBuilder.buildCopilotPrompt(
      context: ctx,
      userInput: userInput,
      n: n,
    );
  }

  double _typeWeight(String type) {
    switch (type) {
      case 'memory':
        return 1.25;
      case 'starred_message':
        return 1.1;
      case 'temp_chat':
        return 0.9;
      default:
        return 1.0;
    }
  }
}
