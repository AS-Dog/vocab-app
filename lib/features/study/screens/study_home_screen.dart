import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/daily_review_provider.dart';
import '../providers/flashcard_session_provider.dart';

class StudyHomeScreen extends ConsumerWidget {
  const StudyHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dueCount = ref.watch(dueWordsCountProvider);
    final stats = ref.watch(todayStatsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('学习')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: MediaQuery.of(context).padding.top + 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.local_fire_department,
                    size: 48, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text('今日学习', style: Theme.of(context).textTheme.headlineMedium),
              ],
            ),
            const SizedBox(height: 32),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    dueCount.when(
                      data: (count) => Text('$count',
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              )),
                      loading: () => const CircularProgressIndicator(),
                      error: (_, __) => const Text('--'),
                    ),
                    const SizedBox(height: 8),
                    const Text('待复习单词'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            stats.whenOrNull(
                  data: (s) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatItem(label: '今日完成', value: '${s.reviewsDone}'),
                          _StatItem(label: '学习时间', value: '${s.studyDurationSeconds ~/ 60}分钟'),
                        ],
                      ),
                    ),
                  ),
                ) ??
                const SizedBox.shrink(),
            const Spacer(),
            SizedBox(
              height: 56,
              child: FilledButton.icon(
                onPressed: () async {
                  final sessionNotifier = ref.read(flashcardSessionProvider.notifier);
                  await sessionNotifier.loadDueWords();
                  if (context.mounted) {
                    context.push('/study/session');
                  }
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('开始学习', style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                )),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
