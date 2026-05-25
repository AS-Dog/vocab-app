class SM2Result {
  final double easeFactor;
  final double interval;
  final int repetitions;
  final DateTime nextReviewDate;

  SM2Result({
    required this.easeFactor,
    required this.interval,
    required this.repetitions,
    required this.nextReviewDate,
  });
}

class SpacedRepetitionService {
  static const double defaultEaseFactor = 2.5;
  static const double minEaseFactor = 1.3;

  SM2Result calculateReview({
    required int quality,
    required double currentEaseFactor,
    required double currentInterval,
    required int repetitions,
  }) {
    double newEaseFactor;
    double newInterval;
    int newRepetitions;

    if (quality >= 3) {
      switch (repetitions) {
        case 0:
          newInterval = 1;
          break;
        case 1:
          newInterval = 6;
          break;
        default:
          newInterval = currentInterval * currentEaseFactor;
      }
      newRepetitions = repetitions + 1;
      newEaseFactor = currentEaseFactor +
          (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02));
    } else {
      newRepetitions = 0;
      newInterval = 1;
      newEaseFactor = currentEaseFactor;
    }

    if (newEaseFactor < minEaseFactor) {
      newEaseFactor = minEaseFactor;
    }

    final nextReviewDate = DateTime.now().add(
      Duration(days: newInterval.round()),
    );

    return SM2Result(
      easeFactor: newEaseFactor,
      interval: newInterval,
      repetitions: newRepetitions,
      nextReviewDate: nextReviewDate,
    );
  }

  int mapSwipeToQuality({required bool isKnown}) {
    return isKnown ? 4 : 1;
  }
}
