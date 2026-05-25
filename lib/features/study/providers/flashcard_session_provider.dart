import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/database/database_helper.dart';
import '../../../data/database/models.dart';
import '../../../domain/services/spaced_repetition_service.dart';
import '../../../domain/services/study_scheduler_service.dart';
import '../../words/providers/word_list_provider.dart';

class FlashcardSessionState {
  final List<Word> dueWords;
  final int currentIndex;
  final int wordsStudied;
  final int wordsCorrect;
  final bool isFlipped;
  final bool isSessionComplete;
  final Duration elapsedTime;
  final DateTime? sessionStartTime;
  final String? errorMessage;
  final bool isLoading;

  const FlashcardSessionState({
    this.dueWords = const [],
    this.currentIndex = 0,
    this.wordsStudied = 0,
    this.wordsCorrect = 0,
    this.isFlipped = false,
    this.isSessionComplete = false,
    this.elapsedTime = Duration.zero,
    this.sessionStartTime,
    this.errorMessage,
    this.isLoading = false,
  });

  FlashcardSessionState copyWith({
    List<Word>? dueWords,
    int? currentIndex,
    int? wordsStudied,
    int? wordsCorrect,
    bool? isFlipped,
    bool? isSessionComplete,
    Duration? elapsedTime,
    DateTime? sessionStartTime,
    String? errorMessage,
    bool? isLoading,
  }) {
    return FlashcardSessionState(
      dueWords: dueWords ?? this.dueWords,
      currentIndex: currentIndex ?? this.currentIndex,
      wordsStudied: wordsStudied ?? this.wordsStudied,
      wordsCorrect: wordsCorrect ?? this.wordsCorrect,
      isFlipped: isFlipped ?? this.isFlipped,
      isSessionComplete: isSessionComplete ?? this.isSessionComplete,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      sessionStartTime: sessionStartTime ?? this.sessionStartTime,
      errorMessage: errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  Word? get currentWord {
    if (currentIndex < dueWords.length) return dueWords[currentIndex];
    return null;
  }
}

class FlashcardSessionNotifier extends StateNotifier<FlashcardSessionState> {
  final SpacedRepetitionService _srService;
  final StudySchedulerService _scheduler;
  Timer? _timer;

  FlashcardSessionNotifier(this._srService, this._scheduler)
      : super(const FlashcardSessionState());

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> loadDueWords() async {
    state = state.copyWith(isLoading: true);
    try {
      final words = await _scheduler.getDueWords();
      state = state.copyWith(
        dueWords: words,
        isLoading: false,
        sessionStartTime: DateTime.now(),
      );
      _startTimer();
    } catch (e) {
      state = state.copyWith(errorMessage: '加载失败: $e', isLoading: false);
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.sessionStartTime != null && !state.isSessionComplete) {
        state = state.copyWith(
          elapsedTime: DateTime.now().difference(state.sessionStartTime!),
        );
      }
    });
  }

  void flipCard() {
    state = state.copyWith(isFlipped: !state.isFlipped);
  }

  Future<void> markKnown() async {
    await _recordReview(isKnown: true);
    state = state.copyWith(wordsCorrect: state.wordsCorrect + 1);
  }

  Future<void> markUnknown() async {
    await _recordReview(isKnown: false);
  }

  Future<void> _recordReview({required bool isKnown}) async {
    final word = state.currentWord;
    if (word == null || word.id == null) return;

    final quality = _srService.mapSwipeToQuality(isKnown: isKnown);
    final lastRecord = await DatabaseHelper.getLatestRecordForWord(word.id!);
    final result = _srService.calculateReview(
      quality: quality,
      currentEaseFactor:
          lastRecord?.easeFactor ?? SpacedRepetitionService.defaultEaseFactor,
      currentInterval: lastRecord?.interval ?? 0,
      repetitions: lastRecord?.repetitions ?? 0,
    );

    await DatabaseHelper.insertReviewRecord(ReviewRecord(
      wordId: word.id!,
      reviewDate: DateTime.now(),
      easeFactor: result.easeFactor,
      interval: result.interval,
      repetitions: result.repetitions,
      nextReviewDate: result.nextReviewDate,
      quality: quality,
    ));

    final newIndex = state.currentIndex + 1;
    final isComplete = newIndex >= state.dueWords.length;
    state = state.copyWith(
      currentIndex: newIndex,
      wordsStudied: state.wordsStudied + 1,
      isFlipped: false,
      isSessionComplete: isComplete,
    );

    if (isComplete) {
      _timer?.cancel();
      await _saveSession();
    }
  }

  Future<void> _saveSession() async {
    await DatabaseHelper.insertSession(StudySession(
      date: DateTime.now(),
      durationSeconds: state.elapsedTime.inSeconds,
      wordsStudied: state.wordsStudied,
      wordsCorrect: state.wordsCorrect,
    ));
  }

  void reset() {
    _timer?.cancel();
    state = const FlashcardSessionState();
  }
}

final flashcardSessionProvider = StateNotifierProvider<
    FlashcardSessionNotifier, FlashcardSessionState>((ref) {
  return FlashcardSessionNotifier(
    ref.watch(spacedRepetitionServiceProvider),
    ref.watch(studySchedulerServiceProvider),
  );
});
