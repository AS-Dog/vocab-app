import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../data/database/database_helper.dart';
import '../providers/word_list_provider.dart';
import '../widgets/word_card_tile.dart';
import '../widgets/batch_import_dialog.dart';

class WordListScreen extends ConsumerWidget {
  const WordListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wordsAsync = ref.watch(wordListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的单词本'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_upload_outlined),
            onPressed: () => showDialog(
              context: context,
              builder: (_) => const BatchImportDialog(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/words/add'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: '搜索单词或释义...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
            ),
          ),
          Expanded(
            child: wordsAsync.when(
              data: (words) {
                if (words.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.menu_book, size: 64,
                            color: Theme.of(context).colorScheme.outline),
                        const SizedBox(height: 16),
                        Text('还没有单词', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text('点击右上角 + 添加第一个单词',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.outline)),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: words.length,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemBuilder: (_, i) => WordCardTile(
                    word: words[i],
                    onTap: () => context.push('/words/${words[i].id}/edit'),
                    onDelete: () async {
                      await DatabaseHelper.deleteWord(words[i].id!);
                      ref.read(wordListRefreshProvider.notifier).update((s) => s + 1);
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Center(child: Text('加载失败')),
            ),
          ),
        ],
      ),
    );
  }
}
