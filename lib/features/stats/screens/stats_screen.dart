import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/stats_provider.dart';
import '../widgets/streak_card.dart';
import '../widgets/calendar_heatmap.dart';
import '../widgets/mastered_progress_card.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('学习统计')),
      body: stats.isLoading
          ? const Center(child: CircularProgressIndicator())
          : stats.errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('加载失败: ${stats.errorMessage}'),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () =>
                            ref.read(statsProvider.notifier).loadStats(),
                        child: const Text('重试'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => ref.read(statsProvider.notifier).loadStats(),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      StreakCard(
                        currentStreak: stats.currentStreak,
                        longestStreak: stats.longestStreak,
                        todayMinutes: stats.todayStudyMinutes,
                      ),
                      const SizedBox(height: 16),
                      MasteredProgressCard(
                        total: stats.totalWords,
                        mastered: stats.masteredWords,
                        learning: stats.learningWords,
                        newWords: stats.newWords,
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('学习热力图',
                                  style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 16),
                              CalendarHeatmap(
                                  activities: stats.recentActivity),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
