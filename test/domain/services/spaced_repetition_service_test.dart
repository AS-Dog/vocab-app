import 'package:flutter_test/flutter_test.dart';
import 'package:vocab_app/domain/services/spaced_repetition_service.dart';

void main() {
  late SpacedRepetitionService service;

  setUp(() {
    service = SpacedRepetitionService();
  });

  group('SpacedRepetitionService', () {
    test('first correct answer sets interval to 1 day', () {
      final result = service.calculateReview(
        quality: 4,
        currentEaseFactor: 2.5,
        currentInterval: 0,
        repetitions: 0,
      );
      expect(result.interval, 1);
      expect(result.repetitions, 1);
    });

    test('second correct answer sets interval to 6 days', () {
      final result = service.calculateReview(
        quality: 4,
        currentEaseFactor: 2.5,
        currentInterval: 1,
        repetitions: 1,
      );
      expect(result.interval, 6);
      expect(result.repetitions, 2);
    });

    test('subsequent correct answers multiply interval by EF', () {
      final result = service.calculateReview(
        quality: 4,
        currentEaseFactor: 2.5,
        currentInterval: 6,
        repetitions: 2,
      );
      expect(result.interval, 15); // 6 * 2.5
      expect(result.repetitions, 3);
    });

    test('incorrect answer resets to 1 day', () {
      final result = service.calculateReview(
        quality: 1,
        currentEaseFactor: 2.5,
        currentInterval: 15,
        repetitions: 3,
      );
      expect(result.interval, 1);
      expect(result.repetitions, 0);
    });

    test('ease factor never goes below minimum', () {
      final result = service.calculateReview(
        quality: 0,
        currentEaseFactor: 1.3,
        currentInterval: 1,
        repetitions: 0,
      );
      expect(result.easeFactor, greaterThanOrEqualTo(1.3));
    });

    test('mapSwipeToQuality returns 4 for known, 1 for unknown', () {
      expect(service.mapSwipeToQuality(isKnown: true), 4);
      expect(service.mapSwipeToQuality(isKnown: false), 1);
    });
  });
}
