import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/spelling_test_provider.dart';

class SpellingTestScreen extends ConsumerWidget {
  const SpellingTestScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(spellingTestProvider);
    final notifier = ref.read(spellingTestProvider.notifier);

    if (state.testWords.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('拼写测试')),
        body: const Center(child: Text('暂无单词，请先添加单词')),
      );
    }

    if (state.isComplete) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/test/result');
      });
      return const SizedBox.shrink();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${state.currentIndex + 1} / ${state.testWords.length}'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            ref.read(spellingTestProvider.notifier).reset();
            context.pop();
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (state.currentIndex) / state.testWords.length,
            ),
            const SizedBox(height: 48),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Text(state.currentWord?.definition ?? '',
                        style: Theme.of(context).textTheme.headlineMedium,
                        textAlign: TextAlign.center),
                    if (state.currentWord?.partOfSpeech != null) ...[
                      const SizedBox(height: 8),
                      Chip(label: Text(state.currentWord!.partOfSpeech!)),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: '输入单词...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.lightbulb_outline),
                  onPressed: () => notifier.showHint(),
                ),
              ),
              onChanged: notifier.updateInput,
              onSubmitted: (_) => notifier.submitAnswer(),
            ),
            if (state.hintText != null) ...[
              const SizedBox(height: 8),
              Text(state.hintText!,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        letterSpacing: 4,
                        color: Theme.of(context).colorScheme.primary,
                      )),
            ],
            if (state.showResult) ...[
              const SizedBox(height: 24),
              Icon(
                state.isCorrect ? Icons.check_circle : Icons.cancel,
                size: 48,
                color: state.isCorrect ? Colors.green : Colors.red,
              ),
              const SizedBox(height: 8),
              Text(
                state.isCorrect ? '正确！' : '错误！正确答案: ${state.currentWord?.word}',
                style: TextStyle(
                  color: state.isCorrect ? Colors.green : Colors.red,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: state.showResult
                  ? FilledButton(
                      onPressed: () => notifier.nextWord(),
                      child: Text(state.currentIndex + 1 >= state.testWords.length
                          ? '查看结果'
                          : '下一题'),
                    )
                  : FilledButton(
                      onPressed: () => notifier.submitAnswer(),
                      child: const Text('提交'),
                    ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
