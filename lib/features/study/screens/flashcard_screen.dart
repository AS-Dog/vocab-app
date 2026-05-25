import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/flashcard_session_provider.dart';
import '../widgets/flashcard_widget.dart';

class FlashcardScreen extends ConsumerWidget {
  const FlashcardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(flashcardSessionProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _showExitDialog(context, ref);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => _showExitDialog(context, ref),
          ),
          title: state.dueWords.isNotEmpty
              ? Text('${state.currentIndex + 1} / ${state.dueWords.length}')
              : null,
        ),
        body: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : state.dueWords.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.celebration,
                            size: 64, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(height: 16),
                        const Text('所有单词都已复习完毕！'),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () => context.pop(),
                          child: const Text('返回'),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      LinearProgressIndicator(
                        value: state.dueWords.isNotEmpty
                            ? state.currentIndex / state.dueWords.length
                            : 0,
                      ),
                      Expanded(
                        flex: 3,
                        child: state.currentWord != null
                            ? FlashcardWidget(
                                word: state.currentWord!,
                                isFlipped: state.isFlipped,
                                onTap: () =>
                                    ref.read(flashcardSessionProvider.notifier).flipCard(),
                              )
                            : const SizedBox.shrink(),
                      ),
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  _ActionButton(
                                    label: '不认识',
                                    icon: Icons.close,
                                    color: Colors.red,
                                    onPressed: () => ref
                                        .read(flashcardSessionProvider.notifier)
                                        .markUnknown(),
                                  ),
                                  _ActionButton(
                                    label: '认识',
                                    icon: Icons.check,
                                    color: Colors.green,
                                    onPressed: () => ref
                                        .read(flashcardSessionProvider.notifier)
                                        .markKnown(),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                '点击卡片翻转查看释义',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.outline,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  void _showExitDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('退出学习'),
        content: const Text('确定要退出当前学习会话吗？进度将会保存。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('继续学习')),
          TextButton(
            onPressed: () {
              Navigator.pop(c);
              context.pop();
            },
            child: const Text('退出'),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 72,
          height: 72,
          child: FloatingActionButton(
            backgroundColor: color,
            onPressed: onPressed,
            child: Icon(icon, color: Colors.white, size: 32),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
