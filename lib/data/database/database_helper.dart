import 'package:sqflite/sqflite.dart';
import 'app_database.dart';
import 'models.dart';

class DatabaseHelper {
  static Database? _db;

  static Future<Database> get db async {
    _db ??= await AppDatabase.database;
    return _db!;
  }

  // ── Words ──

  static Future<List<Word>> getAllWords({String? searchQuery}) async {
    final database = await db;
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final q = '%$searchQuery%';
      final rows = await database.query('words',
          where: 'word LIKE ? OR definition LIKE ?',
          whereArgs: [q, q],
          orderBy: 'updated_at DESC');
      return rows.map(Word.fromMap).toList();
    }
    final rows =
        await database.query('words', orderBy: 'updated_at DESC');
    return rows.map(Word.fromMap).toList();
  }

  static Future<Word?> getWordById(int id) async {
    final database = await db;
    final rows =
        await database.query('words', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Word.fromMap(rows.first);
  }

  static Future<List<Word>> getWordsByIds(List<int> ids) async {
    if (ids.isEmpty) return [];
    final database = await db;
    final placeholders = ids.map((_) => '?').join(',');
    final rows = await database.rawQuery(
        'SELECT * FROM words WHERE id IN ($placeholders)', ids);
    return rows.map(Word.fromMap).toList();
  }

  static Future<List<Word>> getWordsNotInIds(List<int> ids,
      {int limit = 20}) async {
    final database = await db;
    if (ids.isEmpty) {
      final rows =
          await database.query('words', limit: limit, orderBy: 'RANDOM()');
      return rows.map(Word.fromMap).toList();
    }
    final placeholders = ids.map((_) => '?').join(',');
    final rows = await database.rawQuery(
        'SELECT * FROM words WHERE id NOT IN ($placeholders) ORDER BY RANDOM() LIMIT ?',
        [...ids, limit]);
    return rows.map(Word.fromMap).toList();
  }

  static Future<int> insertWord(Word word) async {
    final database = await db;
    final map = word.toMap();
    map.remove('id');
    return database.insert('words', map);
  }

  static Future<int> updateWord(Word word) async {
    final database = await db;
    return database.update('words', word.toMap(),
        where: 'id = ?', whereArgs: [word.id]);
  }

  static Future<int> deleteWord(int id) async {
    final database = await db;
    return database.delete('words', where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> countWords() async {
    final database = await db;
    final result =
        await database.rawQuery('SELECT COUNT(*) as count FROM words');
    return (result.first['count'] as int?) ?? 0;
  }

  static Future<void> batchInsertWords(List<Word> words) async {
    final database = await db;
    final batch = database.batch();
    for (final word in words) {
      final map = word.toMap();
      map.remove('id');
      batch.insert('words', map);
    }
    await batch.commit(noResult: true);
  }

  // ── Review Records ──

  static Future<List<ReviewRecord>> getDueRecords(DateTime now) async {
    final database = await db;
    final rows = await database.query('review_records',
        where: 'next_review_date <= ?', whereArgs: [now.toIso8601String()]);
    return rows.map(ReviewRecord.fromMap).toList();
  }

  static Future<ReviewRecord?> getLatestRecordForWord(int wordId) async {
    final database = await db;
    final rows = await database.query('review_records',
        where: 'word_id = ?',
        whereArgs: [wordId],
        orderBy: 'review_date DESC',
        limit: 1);
    if (rows.isEmpty) return null;
    return ReviewRecord.fromMap(rows.first);
  }

  static Future<List<int>> getAllLearnedWordIds() async {
    final database = await db;
    final rows = await database.rawQuery(
        'SELECT DISTINCT word_id FROM review_records');
    return rows.map((r) => r['word_id'] as int).toList();
  }

  static Future<int> insertReviewRecord(ReviewRecord record) async {
    final database = await db;
    final map = record.toMap();
    map.remove('id');
    return database.insert('review_records', map);
  }

  static Future<int> getReviewCountBetween(
      DateTime start, DateTime end) async {
    final database = await db;
    final result = await database.rawQuery(
        'SELECT COUNT(*) as count FROM review_records WHERE review_date >= ? AND review_date < ?',
        [start.toIso8601String(), end.toIso8601String()]);
    return (result.first['count'] as int?) ?? 0;
  }

  static Future<MasteryStats> getMasteryStats() async {
    final database = await db;
    final rows = await database.rawQuery('''
      SELECT word_id, MAX(interval) as max_interval
      FROM review_records
      GROUP BY word_id
    ''');
    int mastered = 0;
    int learning = 0;
    for (final row in rows) {
      final interval = (row['max_interval'] as num).toDouble();
      if (interval >= 21) {
        mastered++;
      } else if (interval > 0) {
        learning++;
      }
    }
    return MasteryStats(mastered: mastered, learning: learning);
  }

  // ── Study Sessions ──

  static Future<int> insertSession(StudySession session) async {
    final database = await db;
    final map = session.toMap();
    map.remove('id');
    return database.insert('study_sessions', map);
  }

  static Future<List<StudySession>> getSessionsBetween(
      DateTime start, DateTime end) async {
    final database = await db;
    final rows = await database.query('study_sessions',
        where: 'date >= ? AND date < ?',
        whereArgs: [start.toIso8601String(), end.toIso8601String()]);
    return rows.map(StudySession.fromMap).toList();
  }

  static Future<List<StudySession>> getRecentSessions(int days) async {
    final start = DateTime.now().subtract(Duration(days: days));
    return getSessionsBetween(start, DateTime.now());
  }

  // ── Spelling Test Records ──

  static Future<int> insertSpellingRecord(SpellingTestRecord record) async {
    final database = await db;
    final map = record.toMap();
    map.remove('id');
    return database.insert('spelling_test_records', map);
  }

  static Future<int> getCorrectCountForWord(int wordId) async {
    final database = await db;
    final result = await database.rawQuery(
        'SELECT COUNT(*) as count FROM spelling_test_records WHERE word_id = ? AND correct = 1',
        [wordId]);
    return (result.first['count'] as int?) ?? 0;
  }

  static Future<int> getTotalCountForWord(int wordId) async {
    final database = await db;
    final result = await database.rawQuery(
        'SELECT COUNT(*) as count FROM spelling_test_records WHERE word_id = ?',
        [wordId]);
    return (result.first['count'] as int?) ?? 0;
  }
}
