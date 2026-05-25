import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/database/database_helper.dart';
import '../../../data/database/models.dart';

class DailyActivity {
  final DateTime date;
  final int count;
  DailyActivity({required this.date, required this.count});
}

class StatsState {
  final int totalWords;
  final int masteredWords;
  final int learningWords;
  final int newWords;
  final int currentStreak;
  final int longestStreak;
  final int todayStudyMinutes;
  final List<DailyActivity> recentActivity;
  final bool isLoading;
  final String? errorMessage;

  const StatsState({
    this.totalWords = 0,
    this.masteredWords = 0,
    this.learningWords = 0,
    this.newWords = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.todayStudyMinutes = 0,
    this.recentActivity = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  StatsState copyWith({
    int? totalWords,
    int? masteredWords,
    int? learningWords,
    int? newWords,
    int? currentStreak,
    int? longestStreak,
    int? todayStudyMinutes,
    List<DailyActivity>? recentActivity,
    bool? isLoading,
    String? errorMessage,
  }) {
    return StatsState(
      totalWords: totalWords ?? this.totalWords,
      masteredWords: masteredWords ?? this.masteredWords,
      learningWords: learningWords ?? this.learningWords,
      newWords: newWords ?? this.newWords,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      todayStudyMinutes: todayStudyMinutes ?? this.todayStudyMinutes,
      recentActivity: recentActivity ?? this.recentActivity,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class StatsNotifier extends StateNotifier<StatsState> {
  StatsNotifier() : super(const StatsState(isLoading: true)) {
    loadStats();
  }

  Future<void> loadStats() async {
    state = state.copyWith(isLoading: true);
    try {
      final totalWords = await DatabaseHelper.countWords();
      final reviewStats = await DatabaseHelper.getMasteryStats();
      final sessions = await DatabaseHelper.getRecentSessions(90);
      final streak = _calculateStreak(sessions);
      final todayMinutes = await _getTodayMinutes();
      final activity = _buildActivityData(sessions);

      state = StatsState(
        totalWords: totalWords,
        masteredWords: reviewStats.mastered,
        learningWords: reviewStats.learning,
        newWords: totalWords - reviewStats.mastered - reviewStats.learning,
        currentStreak: streak.current,
        longestStreak: streak.longest,
        todayStudyMinutes: todayMinutes,
        recentActivity: activity,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: '$e');
    }
  }

  ({int current, int longest}) _calculateStreak(List<StudySession> sessions) {
    if (sessions.isEmpty) return (current: 0, longest: 0);

    final dates = sessions
        .map((s) => DateTime(s.date.year, s.date.month, s.date.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    int current = 0;
    int longest = 0;
    int streak = 0;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    DateTime? expected = todayDate;

    for (final date in dates) {
      if (expected != null && date == expected) {
        streak++;
        expected = expected.subtract(const Duration(days: 1));
      } else {
        if (streak > longest) longest = streak;
        if (expected == todayDate) current = streak;
        streak = date == todayDate ? 1 : 0;
        expected = date.subtract(const Duration(days: 1));
      }
    }
    if (streak > longest) longest = streak;
    if (expected == todayDate) current = streak;

    return (current: current, longest: longest);
  }

  Future<int> _getTodayMinutes() async {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final end = start.add(const Duration(days: 1));
    final sessions =
        await DatabaseHelper.getSessionsBetween(start, end);
    final totalSeconds =
        sessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);
    return totalSeconds ~/ 60;
  }

  List<DailyActivity> _buildActivityData(List<StudySession> sessions) {
    final map = <DateTime, int>{};
    for (final s in sessions) {
      final day = DateTime(s.date.year, s.date.month, s.date.day);
      map[day] = (map[day] ?? 0) + 1;
    }

    final result = <DailyActivity>[];
    final now = DateTime.now();
    for (int i = 180; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: i));
      result.add(DailyActivity(date: day, count: map[day] ?? 0));
    }
    return result;
  }
}

final statsProvider =
    StateNotifierProvider<StatsNotifier, StatsState>((ref) {
  return StatsNotifier();
});
