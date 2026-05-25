import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/database/database_helper.dart';
import '../../../domain/services/study_scheduler_service.dart';
import '../../words/providers/word_list_provider.dart';

final todayStatsProvider = FutureProvider<DailyStats>((ref) async {
  final scheduler = ref.watch(studySchedulerServiceProvider);
  return scheduler.getTodayStats();
});

final dueWordsCountProvider = FutureProvider<int>((ref) async {
  final now = DateTime.now();
  final dueRecords = await DatabaseHelper.getDueRecords(now);
  final learnedIds = await DatabaseHelper.getAllLearnedWordIds();
  final newWords =
      await DatabaseHelper.getWordsNotInIds(learnedIds, limit: 100);
  return dueRecords.length + newWords.length;
});
