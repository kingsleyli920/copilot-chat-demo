class KnowledgeItem {
  KnowledgeItem({
    required this.id,
    required this.type,
    required this.refId,
    required this.text,
    required this.embedding,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String type;
  final String? refId;
  final String text;
  final List<double> embedding;
  final int createdAt;
  final int updatedAt;

  KnowledgeItem copyWith({
    String? id,
    String? type,
    String? refId,
    String? text,
    List<double>? embedding,
    int? createdAt,
    int? updatedAt,
  }) {
    return KnowledgeItem(
      id: id ?? this.id,
      type: type ?? this.type,
      refId: refId ?? this.refId,
      text: text ?? this.text,
      embedding: embedding ?? this.embedding,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
