import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/chat_message.dart';
import '../models/cold_archive_record.dart';
import '../models/knowledge_item.dart';
import '../models/training_dataset.dart';

class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();
  static const String _dbName = 'ai_im_demo.db';
  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    final String path = p.join(await getDatabasesPath(), _dbName);
    _db = await openDatabase(
      path,
      version: 4,
      onCreate: (Database database, int version) async {
        await _createBaseTables(database);
        await _createTrainingTable(database);
        await _createColdArchiveTable(database);
      },
      onUpgrade: (Database database, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
          await _createTrainingTable(database);
        }
        if (oldVersion < 3) {
          await _createColdArchiveTable(database);
        }
        if (oldVersion < 4) {
          await database.execute(
            'ALTER TABLE cold_archive_records ADD COLUMN source_created_at INTEGER',
          );
        }
      },
    );
    return _db!;
  }

  Future<void> _createBaseTables(Database database) async {
    await database.execute('''
      CREATE TABLE messages(
        id TEXT PRIMARY KEY,
        conversation_id TEXT,
        sender_id TEXT,
        role TEXT,
        content TEXT,
        created_at INTEGER,
        is_starred INTEGER
      );
    ''');

    await database.execute('''
      CREATE TABLE knowledge_items(
        id TEXT PRIMARY KEY,
        type TEXT,
        ref_id TEXT,
        text TEXT,
        embedding TEXT,
        created_at INTEGER,
        updated_at INTEGER
      );
    ''');
    await database.execute(
      'CREATE INDEX idx_messages_conv_created ON messages(conversation_id, created_at);',
    );
    await database.execute(
      'CREATE INDEX idx_knowledge_type_created ON knowledge_items(type, created_at);',
    );
    await database.execute(
      'CREATE INDEX idx_knowledge_ref ON knowledge_items(ref_id);',
    );
  }

  Future<void> _createTrainingTable(Database database) async {
    await database.execute('''
      CREATE TABLE IF NOT EXISTS training_datasets(
        id TEXT PRIMARY KEY,
        date_key TEXT,
        file_path TEXT,
        status TEXT,
        created_at INTEGER
      );
    ''');
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_training_date ON training_datasets(date_key);',
    );
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_training_status ON training_datasets(status);',
    );
  }

  Future<void> _createColdArchiveTable(Database database) async {
    await database.execute('''
      CREATE TABLE IF NOT EXISTS cold_archive_records(
        id TEXT PRIMARY KEY,
        knowledge_id TEXT,
        text TEXT,
        archived_at INTEGER,
        cloud_status TEXT,
        source_created_at INTEGER
      );
    ''');
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_cold_archive_time ON cold_archive_records(archived_at);',
    );
  }

  Future<void> upsertMessage(ChatMessage message) async {
    final Database database = await db;
    await database.insert(
      'messages',
      message.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ChatMessage>> listMessages(String conversationId) async {
    final Database database = await db;
    final List<Map<String, Object?>> rows = await database.query(
      'messages',
      where: 'conversation_id = ?',
      whereArgs: <Object?>[conversationId],
      orderBy: 'created_at ASC',
    );
    return rows.map(ChatMessage.fromMap).toList();
  }

  Future<List<ChatMessage>> listAllMessages() async {
    final Database database = await db;
    final List<Map<String, Object?>> rows = await database.query(
      'messages',
      orderBy: 'created_at ASC',
    );
    return rows.map(ChatMessage.fromMap).toList();
  }

  Future<void> setMessageStarred(String messageId, bool starred) async {
    final Database database = await db;
    await database.update(
      'messages',
      <String, Object?>{'is_starred': starred ? 1 : 0},
      where: 'id = ?',
      whereArgs: <Object?>[messageId],
    );
  }

  Future<ChatMessage?> getMessageById(String id) async {
    final Database database = await db;
    final List<Map<String, Object?>> rows = await database.query(
      'messages',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ChatMessage.fromMap(rows.first);
  }

  Future<void> upsertKnowledgeItem(KnowledgeItem item) async {
    final Database database = await db;
    await database.insert('knowledge_items', <String, Object?>{
      'id': item.id,
      'type': item.type,
      'ref_id': item.refId,
      'text': item.text,
      'embedding': jsonEncode(item.embedding),
      'created_at': item.createdAt,
      'updated_at': item.updatedAt,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteKnowledgeByRefAndType(String refId, String type) async {
    final Database database = await db;
    await database.delete(
      'knowledge_items',
      where: 'ref_id = ? AND type = ?',
      whereArgs: <Object?>[refId, type],
    );
  }

  Future<List<KnowledgeItem>> listKnowledge({
    String? type,
    bool onlyRecentTemp = false,
  }) async {
    final Database database = await db;
    final int now = DateTime.now().millisecondsSinceEpoch;
    final int oneYearAgo = now - const Duration(days: 365).inMilliseconds;

    final List<String> whereParts = <String>[];
    final List<Object?> args = <Object?>[];
    if (type != null) {
      whereParts.add('type = ?');
      args.add(type);
    }
    if (onlyRecentTemp) {
      whereParts.add('(type != ? OR created_at >= ?)');
      args.add('temp_chat');
      args.add(oneYearAgo);
    }

    final List<Map<String, Object?>> rows = await database.query(
      'knowledge_items',
      where: whereParts.isEmpty ? null : whereParts.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'updated_at DESC',
    );
    return rows.map(_knowledgeFromMap).toList();
  }

  Future<void> updateKnowledgeText(String id, String text) async {
    final Database database = await db;
    await database.update(
      'knowledge_items',
      <String, Object?>{
        'text': text,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );

    final List<Map<String, Object?>> rows = await database.query(
      'knowledge_items',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return;
    final KnowledgeItem item = _knowledgeFromMap(rows.first);
    if (item.type == 'starred_message' && item.refId != null) {
      await database.update(
        'messages',
        <String, Object?>{'content': text},
        where: 'id = ?',
        whereArgs: <Object?>[item.refId],
      );
    }
  }

  Future<void> deleteKnowledgeItem(String id) async {
    final Database database = await db;
    await database.delete(
      'knowledge_items',
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<List<KnowledgeItem>> listOldTempKnowledge(int cutoffMillis) async {
    final Database database = await db;
    final List<Map<String, Object?>> rows = await database.query(
      'knowledge_items',
      where: 'type = ? AND created_at < ?',
      whereArgs: <Object?>['temp_chat', cutoffMillis],
      orderBy: 'created_at ASC',
    );
    return rows.map(_knowledgeFromMap).toList();
  }

  Future<void> deleteKnowledgeItemsByIds(List<String> ids) async {
    if (ids.isEmpty) return;
    final Database database = await db;
    final String placeholders = List<String>.filled(ids.length, '?').join(',');
    await database.delete(
      'knowledge_items',
      where: 'id IN ($placeholders)',
      whereArgs: ids,
    );
  }

  Future<int> countKnowledgeByType(String type) async {
    final Database database = await db;
    final List<Map<String, Object?>> rows = await database.rawQuery(
      'SELECT COUNT(*) AS c FROM knowledge_items WHERE type = ?',
      <Object?>[type],
    );
    return (rows.first['c'] as int?) ?? 0;
  }

  Future<void> upsertTrainingDataset(TrainingDataset dataset) async {
    final Database database = await db;
    await database.insert(
      'training_datasets',
      dataset.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TrainingDataset>> listTrainingDatasets() async {
    final Database database = await db;
    final List<Map<String, Object?>> rows = await database.query(
      'training_datasets',
      orderBy: 'created_at DESC',
    );
    return rows.map(TrainingDataset.fromMap).toList();
  }

  Future<void> updateTrainingStatus(String id, String status) async {
    final Database database = await db;
    await database.update(
      'training_datasets',
      <String, Object?>{'status': status},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> deleteTrainingDataset(String id) async {
    final Database database = await db;
    await database.delete(
      'training_datasets',
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<int> countActiveTrainingDatasets() async {
    final Database database = await db;
    final List<Map<String, Object?>> rows = await database.rawQuery(
      "SELECT COUNT(*) AS c FROM training_datasets WHERE status != 'deleted'",
    );
    return (rows.first['c'] as int?) ?? 0;
  }

  Future<void> upsertColdArchiveRecord(ColdArchiveRecord record) async {
    final Database database = await db;
    await database.insert(
      'cold_archive_records',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ColdArchiveRecord>> listColdArchiveRecords({
    int limit = 20,
  }) async {
    final Database database = await db;
    final List<Map<String, Object?>> rows = await database.query(
      'cold_archive_records',
      orderBy: 'archived_at DESC',
      limit: limit,
    );
    return rows.map(ColdArchiveRecord.fromMap).toList();
  }

  Future<int> countColdArchiveRecords() async {
    final Database database = await db;
    final List<Map<String, Object?>> rows = await database.rawQuery(
      'SELECT COUNT(*) AS c FROM cold_archive_records',
    );
    return (rows.first['c'] as int?) ?? 0;
  }

  Future<void> clearAllDemoData() async {
    final Database database = await db;
    await database.transaction((Transaction txn) async {
      await txn.delete('messages');
      await txn.delete('knowledge_items');
      await txn.delete('training_datasets');
      await txn.delete('cold_archive_records');
    });
  }

  KnowledgeItem _knowledgeFromMap(Map<String, Object?> map) {
    final String encoded = map['embedding'] as String? ?? '[]';
    final List<dynamic> list = jsonDecode(encoded) as List<dynamic>;
    return KnowledgeItem(
      id: map['id'] as String,
      type: map['type'] as String,
      refId: map['ref_id'] as String?,
      text: map['text'] as String,
      embedding: list.map((dynamic e) => (e as num).toDouble()).toList(),
      createdAt: map['created_at'] as int,
      updatedAt: map['updated_at'] as int,
    );
  }
}
