class Word {
  final int? id;
  final String word;
  final String definition;
  final String? phonetic;
  final String? partOfSpeech;
  final String? exampleSentence;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Word({
    this.id,
    required this.word,
    required this.definition,
    this.phonetic,
    this.partOfSpeech,
    this.exampleSentence,
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'word': word,
      'definition': definition,
      'phonetic': phonetic,
      'part_of_speech': partOfSpeech,
      'example_sentence': exampleSentence,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Word.fromMap(Map<String, dynamic> map) {
    return Word(
      id: map['id'] as int?,
      word: map['word'] as String,
      definition: map['definition'] as String,
      phonetic: map['phonetic'] as String?,
      partOfSpeech: map['part_of_speech'] as String?,
      exampleSentence: map['example_sentence'] as String?,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Word copyWith({
    int? id,
    String? word,
    String? definition,
    String? phonetic,
    String? partOfSpeech,
    String? exampleSentence,
    String? notes,
  }) {
    return Word(
      id: id ?? this.id,
      word: word ?? this.word,
      definition: definition ?? this.definition,
      phonetic: phonetic ?? this.phonetic,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      exampleSentence: exampleSentence ?? this.exampleSentence,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

class ReviewRecord {
  final int? id;
  final int wordId;
  final DateTime reviewDate;
  final double easeFactor;
  final double interval;
  final int repetitions;
  final DateTime nextReviewDate;
  final int quality;

  ReviewRecord({
    this.id,
    required this.wordId,
    required this.reviewDate,
    required this.easeFactor,
    required this.interval,
    required this.repetitions,
    required this.nextReviewDate,
    required this.quality,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'word_id': wordId,
      'review_date': reviewDate.toIso8601String(),
      'ease_factor': easeFactor,
      'interval': interval,
      'repetitions': repetitions,
      'next_review_date': nextReviewDate.toIso8601String(),
      'quality': quality,
    };
  }

  factory ReviewRecord.fromMap(Map<String, dynamic> map) {
    return ReviewRecord(
      id: map['id'] as int?,
      wordId: map['word_id'] as int,
      reviewDate: DateTime.parse(map['review_date'] as String),
      easeFactor: (map['ease_factor'] as num).toDouble(),
      interval: (map['interval'] as num).toDouble(),
      repetitions: map['repetitions'] as int,
      nextReviewDate: DateTime.parse(map['next_review_date'] as String),
      quality: map['quality'] as int,
    );
  }
}

class StudySession {
  final int? id;
  final DateTime date;
  final int durationSeconds;
  final int wordsStudied;
  final int wordsCorrect;

  StudySession({
    this.id,
    required this.date,
    required this.durationSeconds,
    required this.wordsStudied,
    required this.wordsCorrect,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'duration_seconds': durationSeconds,
      'words_studied': wordsStudied,
      'words_correct': wordsCorrect,
    };
  }

  factory StudySession.fromMap(Map<String, dynamic> map) {
    return StudySession(
      id: map['id'] as int?,
      date: DateTime.parse(map['date'] as String),
      durationSeconds: map['duration_seconds'] as int,
      wordsStudied: map['words_studied'] as int,
      wordsCorrect: map['words_correct'] as int,
    );
  }
}

class SpellingTestRecord {
  final int? id;
  final int wordId;
  final DateTime testDate;
  final bool correct;
  final String userInput;

  SpellingTestRecord({
    this.id,
    required this.wordId,
    required this.testDate,
    required this.correct,
    required this.userInput,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'word_id': wordId,
      'test_date': testDate.toIso8601String(),
      'correct': correct ? 1 : 0,
      'user_input': userInput,
    };
  }
}

class MasteryStats {
  final int mastered;
  final int learning;
  MasteryStats({required this.mastered, required this.learning});
}
