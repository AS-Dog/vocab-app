import '../../data/database/database_helper.dart';
import '../../data/database/models.dart';

class DailyStats {
  final int studyDurationSeconds;
  final int wordsStudied;
  final int reviewsDone;

  DailyStats({
    required this.studyDurationSeconds,
    required this.wordsStudied,
    required this.reviewsDone,
  });
}

class StudySchedulerService {
  Future<List<Word>> getDueWords({int dailyNewCardsLimit = 20}) async {
    final now = DateTime.now();
    final dueRecords = await DatabaseHelper.getDueRecords(now);
    final dueWordIds = dueRecords.map((r) => r.wordId).toSet();
    List<Word> dueWords = [];
    if (dueWordIds.isNotEmpty) {
      dueWords = await DatabaseHelper.getWordsByIds(dueWordIds.toList());
    }

    if (dueWords.length < dailyNewCardsLimit) {
      final learnedIds = await DatabaseHelper.getAllLearnedWordIds();
      final newWords = await DatabaseHelper.getWordsNotInIds(
        learnedIds,
        limit: dailyNewCardsLimit - dueWords.length,
      );
      dueWords.addAll(newWords);
    }

    dueWords.shuffle();
    return dueWords;
  }

  Future<DailyStats> getTodayStats() async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final sessions =
        await DatabaseHelper.getSessionsBetween(startOfDay, endOfDay);
    final totalDuration =
        sessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);
    final totalWords =
        sessions.fold<int>(0, (sum, s) => sum + s.wordsStudied);

    final todayReviews = await DatabaseHelper.getReviewCountBetween(
        startOfDay, endOfDay);

    return DailyStats(
      studyDurationSeconds: totalDuration,
      wordsStudied: totalWords,
      reviewsDone: todayReviews,
    );
  }
}
