import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/word_form_provider.dart';

class WordFormScreen extends ConsumerWidget {
  final int? editWordId;
  const WordFormScreen({super.key, this.editWordId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.watch(wordFormProviderFamily(editWordId).notifier);
    final state = ref.watch(wordFormProviderFamily(editWordId));

    if (state.isSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.canPop()) context.pop();
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(state.isEditing ? '编辑单词' : '添加单词'),
        actions: [
          TextButton(
            onPressed: state.isSubmitting ? null : () => notifier.save(),
            child: const Text('保存'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: '单词 *'),
              onChanged: notifier.updateWord,
              controller: TextEditingController(text: state.word),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(labelText: '音标'),
              onChanged: notifier.updatePhonetic,
              controller: TextEditingController(text: state.phonetic),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(labelText: '词性 (noun/verb/adj...)'),
              onChanged: notifier.updatePartOfSpeech,
              controller: TextEditingController(text: state.partOfSpeech),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(labelText: '释义 *'),
              maxLines: 3,
              onChanged: notifier.updateDefinition,
              controller: TextEditingController(text: state.definition),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(labelText: '例句'),
              maxLines: 2,
              onChanged: notifier.updateExample,
              controller: TextEditingController(text: state.exampleSentence),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(labelText: '备注'),
              maxLines: 2,
              onChanged: notifier.updateNotes,
              controller: TextEditingController(text: state.notes),
            ),
            if (state.errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(state.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ],
        ),
      ),
    );
  }
}
