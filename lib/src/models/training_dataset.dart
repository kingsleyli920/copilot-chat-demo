class TrainingDataset {
  TrainingDataset({
    required this.id,
    required this.dateKey,
    required this.filePath,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String dateKey;
  final String filePath;
  final String status;
  final int createdAt;

  TrainingDataset copyWith({
    String? id,
    String? dateKey,
    String? filePath,
    String? status,
    int? createdAt,
  }) {
    return TrainingDataset(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      filePath: filePath ?? this.filePath,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'date_key': dateKey,
      'file_path': filePath,
      'status': status,
      'created_at': createdAt,
    };
  }

  static TrainingDataset fromMap(Map<String, Object?> map) {
    return TrainingDataset(
      id: map['id'] as String,
      dateKey: map['date_key'] as String,
      filePath: map['file_path'] as String,
      status: map['status'] as String,
      createdAt: map['created_at'] as int,
    );
  }
}
