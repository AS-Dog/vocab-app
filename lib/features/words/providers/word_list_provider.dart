import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/database/database_helper.dart';
import '../../../data/database/models.dart';
import '../../../domain/services/study_scheduler_service.dart';
import '../../../domain/services/spaced_repetition_service.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

final wordListProvider = StreamProvider<List<Word>>((ref) {
  final query = ref.watch(searchQueryProvider);
  // Poll for changes since sqflite doesn't have streams
  // For simplicity, refresh on query change
  return Stream.fromFuture(DatabaseHelper.getAllWords(searchQuery: query));
});

// Refresh trigger
final wordListRefreshProvider = StateProvider<int>((ref) => 0);

final allWordsProvider = FutureProvider<List<Word>>((ref) {
  ref.watch(wordListRefreshProvider);
  return DatabaseHelper.getAllWords();
});

final spacedRepetitionServiceProvider =
    Provider<SpacedRepetitionService>((ref) {
  return SpacedRepetitionService();
});

final studySchedulerServiceProvider =
    Provider<StudySchedulerService>((ref) {
  return StudySchedulerService();
});
