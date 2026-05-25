import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/spelling_test_provider.dart';

class TestHomeScreen extends ConsumerWidget {
  const TestHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('拼写测试')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 48),
            Icon(Icons.edit_note, size: 80,
                color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 24),
            Text('拼写测试',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text('看释义，写出对应的单词',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 32),
            const Text('选择测试数量', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              alignment: WrapAlignment.center,
              children: [10, 20, 50].map((count) {
                return ChoiceChip(
                  label: Text('$count 词'),
                  selected: true,
                  onSelected: (_) {},
                );
              }).toList(),
            ),
            const Spacer(),
            SizedBox(
              height: 56,
              child: FilledButton.icon(
                onPressed: () async {
                  final notifier = ref.read(spellingTestProvider.notifier);
                  await notifier.startTest(wordCount: 10);
                  if (context.mounted) {
                    context.push('/test/session');
                  }
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('开始测试', style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
