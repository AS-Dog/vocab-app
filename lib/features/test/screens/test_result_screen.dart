import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/spelling_test_provider.dart';

class TestResultScreen extends ConsumerWidget {
  const TestResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(spellingTestProvider);
    final notifier = ref.read(spellingTestProvider.notifier);
    final accuracy = state.testWords.isNotEmpty
        ? (state.correctCount / state.testWords.length * 100).round()
        : 0;

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('测试结果'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              SizedBox(
                width: 160,
                height: 160,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 160,
                      height: 160,
                      child: CircularProgressIndicator(
                        value: accuracy / 100,
                        strokeWidth: 12,
                        backgroundColor: Colors.red.shade100,
                        valueColor: AlwaysStoppedAnimation(
                            accuracy >= 60 ? Colors.green : Colors.orange),
                      ),
                    ),
                    Text('$accuracy%',
                        style: Theme.of(context).textTheme.displaySmall),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('${state.correctCount} / ${state.testWords.length} 正确',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 24),
              ...state.results.map((r) => Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: Icon(
                        r.correct ? Icons.check_circle : Icons.cancel,
                        color: r.correct ? Colors.green : Colors.red,
                      ),
                      title: Text(r.word.word),
                      subtitle: Text(r.correct ? r.word.definition : '你输入的: ${r.userInput}'),
                    ),
                  )),
              if (state.results.isEmpty) ...[
                ...state.testWords.map((w) => Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: const Icon(Icons.help_outline),
                        title: Text(w.word),
                        subtitle: Text(w.definition),
                      ),
                    )),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        notifier.reset();
                        context.go('/test');
                      },
                      child: const Text('返回'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        notifier.reset();
                        await notifier.startTest(wordCount: 10);
                        if (context.mounted) {
                          context.go('/test/session');
                        }
                      },
                      child: const Text('再测一次'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
