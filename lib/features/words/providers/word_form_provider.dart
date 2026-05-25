import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/database/database_helper.dart';
import '../../../data/database/models.dart';

class WordFormState {
  final String word;
  final String definition;
  final String phonetic;
  final String partOfSpeech;
  final String exampleSentence;
  final String notes;
  final bool isSubmitting;
  final bool isEditing;
  final String? errorMessage;
  final bool isSuccess;

  const WordFormState({
    this.word = '',
    this.definition = '',
    this.phonetic = '',
    this.partOfSpeech = '',
    this.exampleSentence = '',
    this.notes = '',
    this.isSubmitting = false,
    this.isEditing = false,
    this.errorMessage,
    this.isSuccess = false,
  });

  WordFormState copyWith({
    String? word,
    String? definition,
    String? phonetic,
    String? partOfSpeech,
    String? exampleSentence,
    String? notes,
    bool? isSubmitting,
    bool? isEditing,
    String? errorMessage,
    bool? isSuccess,
  }) {
    return WordFormState(
      word: word ?? this.word,
      definition: definition ?? this.definition,
      phonetic: phonetic ?? this.phonetic,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      exampleSentence: exampleSentence ?? this.exampleSentence,
      notes: notes ?? this.notes,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isEditing: isEditing ?? this.isEditing,
      errorMessage: errorMessage,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

class WordFormNotifier extends StateNotifier<WordFormState> {
  final int? _editWordId;

  WordFormNotifier({int? editWordId})
      : _editWordId = editWordId,
        super(const WordFormState()) {
    if (editWordId != null) {
      _loadWord(editWordId);
    }
  }

  Future<void> _loadWord(int id) async {
    final word = await DatabaseHelper.getWordById(id);
    if (word != null) {
      state = state.copyWith(
        word: word.word,
        definition: word.definition,
        phonetic: word.phonetic ?? '',
        partOfSpeech: word.partOfSpeech ?? '',
        exampleSentence: word.exampleSentence ?? '',
        notes: word.notes ?? '',
        isEditing: true,
      );
    }
  }

  void updateWord(String v) => state = state.copyWith(word: v);
  void updateDefinition(String v) => state = state.copyWith(definition: v);
  void updatePhonetic(String v) => state = state.copyWith(phonetic: v);
  void updatePartOfSpeech(String v) => state = state.copyWith(partOfSpeech: v);
  void updateExample(String v) => state = state.copyWith(exampleSentence: v);
  void updateNotes(String v) => state = state.copyWith(notes: v);

  Future<void> save() async {
    if (state.word.isEmpty || state.definition.isEmpty) {
      state = state.copyWith(errorMessage: '单词和释义不能为空');
      return;
    }
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      if (state.isEditing && _editWordId != null) {
        final existing = await DatabaseHelper.getWordById(_editWordId);
        if (existing != null) {
          await DatabaseHelper.updateWord(existing.copyWith(
            word: state.word,
            definition: state.definition,
            phonetic: state.phonetic.isEmpty ? null : state.phonetic,
            partOfSpeech: state.partOfSpeech.isEmpty ? null : state.partOfSpeech,
            exampleSentence:
                state.exampleSentence.isEmpty ? null : state.exampleSentence,
            notes: state.notes.isEmpty ? null : state.notes,
          ));
        }
      } else {
        await DatabaseHelper.insertWord(Word(
          word: state.word,
          definition: state.definition,
          phonetic: state.phonetic.isEmpty ? null : state.phonetic,
          partOfSpeech:
              state.partOfSpeech.isEmpty ? null : state.partOfSpeech,
          exampleSentence:
              state.exampleSentence.isEmpty ? null : state.exampleSentence,
          notes: state.notes.isEmpty ? null : state.notes,
        ));
      }
      state = state.copyWith(isSubmitting: false, isSuccess: true);
    } catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: '保存失败: $e');
    }
  }
}

final wordFormProviderFamily = StateNotifierProvider.family<WordFormNotifier,
    WordFormState, int?>((ref, editWordId) {
  return WordFormNotifier(editWordId: editWordId);
});
