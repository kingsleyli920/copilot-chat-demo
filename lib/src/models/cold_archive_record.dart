class ColdArchiveRecord {
  ColdArchiveRecord({
    required this.id,
    required this.knowledgeId,
    required this.text,
    required this.archivedAt,
    required this.cloudStatus,
    this.sourceCreatedAt,
  });

  final String id;
  final String knowledgeId;
  final String text;
  final int archivedAt;
  final String cloudStatus;
  /// 原始内容时间（毫秒时间戳），用于显示「内容约 X 天前」
  final int? sourceCreatedAt;

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'knowledge_id': knowledgeId,
      'text': text,
      'archived_at': archivedAt,
      'cloud_status': cloudStatus,
      'source_created_at': sourceCreatedAt,
    };
  }

  static ColdArchiveRecord fromMap(Map<String, Object?> map) {
    return ColdArchiveRecord(
      id: map['id'] as String,
      knowledgeId: map['knowledge_id'] as String,
      text: map['text'] as String,
      archivedAt: map['archived_at'] as int,
      cloudStatus: map['cloud_status'] as String,
      sourceCreatedAt: map['source_created_at'] as int?,
    );
  }
}
