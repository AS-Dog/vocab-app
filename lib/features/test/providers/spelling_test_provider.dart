import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/database/database_helper.dart';
import '../../../data/database/models.dart';

class SpellingResult {
  final Word word;
  final String userInput;
  final bool correct;

  SpellingResult({
    required this.word,
    required this.userInput,
    required this.correct,
  });
}

class SpellingTestState {
  final List<Word> testWords;
  final int currentIndex;
  final List<SpellingResult> results;
  final String userInput;
  final bool isComplete;
  final bool showResult;
  final bool isCorrect;
  final int hintsUsed;
  final String? hintText;

  const SpellingTestState({
    this.testWords = const [],
    this.currentIndex = 0,
    this.results = const [],
    this.userInput = '',
    this.isComplete = false,
    this.showResult = false,
    this.isCorrect = false,
    this.hintsUsed = 0,
    this.hintText,
  });

  SpellingTestState copyWith({
    List<Word>? testWords,
    int? currentIndex,
    List<SpellingResult>? results,
    String? userInput,
    bool? isComplete,
    bool? showResult,
    bool? isCorrect,
    int? hintsUsed,
    String? hintText,
  }) {
    return SpellingTestState(
      testWords: testWords ?? this.testWords,
      currentIndex: currentIndex ?? this.currentIndex,
      results: results ?? this.results,
      userInput: userInput ?? this.userInput,
      isComplete: isComplete ?? this.isComplete,
      showResult: showResult ?? this.showResult,
      isCorrect: isCorrect ?? this.isCorrect,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      hintText: hintText,
    );
  }

  Word? get currentWord {
    if (currentIndex < testWords.length) return testWords[currentIndex];
    return null;
  }

  int get correctCount => results.where((r) => r.correct).length;
}

class SpellingTestNotifier extends StateNotifier<SpellingTestState> {
  SpellingTestNotifier() : super(const SpellingTestState());

  Future<void> startTest({int wordCount = 10}) async {
    final allWords = await DatabaseHelper.getAllWords();
    if (allWords.isEmpty) return;

    final shuffled = List<Word>.from(allWords)..shuffle(Random());
    state = SpellingTestState(
      testWords: shuffled.take(wordCount.clamp(1, allWords.length)).toList(),
    );
  }

  void updateInput(String v) => state = state.copyWith(userInput: v);

  void showHint() {
    final word = state.currentWord;
    if (word == null) return;

    final target = word.word;
    final hintLength = min(state.hintsUsed + 1, target.length);
    final hint =
        target.substring(0, hintLength) + '_' * (target.length - hintLength);

    state = state.copyWith(hintText: hint, hintsUsed: state.hintsUsed + 1);
  }

  Future<void> submitAnswer() async {
    final word = state.currentWord;
    if (word == null || word.id == null) return;

    final isCorrect =
        state.userInput.trim().toLowerCase() == word.word.toLowerCase();

    await DatabaseHelper.insertSpellingRecord(SpellingTestRecord(
      wordId: word.id!,
      testDate: DateTime.now(),
      correct: isCorrect,
      userInput: state.userInput,
    ));

    state = state.copyWith(showResult: true, isCorrect: isCorrect);
  }

  void nextWord() {
    final newIndex = state.currentIndex + 1;
    final isComplete = newIndex >= state.testWords.length;
    state = state.copyWith(
      currentIndex: newIndex,
      isComplete: isComplete,
      showResult: false,
      userInput: '',
      hintText: null,
      hintsUsed: 0,
      results: [...state.results],
    );
  }

  void reset() {
    state = const SpellingTestState();
  }
}

final spellingTestProvider =
    StateNotifierProvider<SpellingTestNotifier, SpellingTestState>((ref) {
  return SpellingTestNotifier();
});
