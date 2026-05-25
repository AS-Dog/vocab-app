import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/database/database_helper.dart';
import '../../../data/database/models.dart';
import '../providers/word_list_provider.dart';

class BatchImportDialog extends ConsumerStatefulWidget {
  const BatchImportDialog({super.key});

  @override
  ConsumerState<BatchImportDialog> createState() => _BatchImportDialogState();
}

class _BatchImportDialogState extends ConsumerState<BatchImportDialog> {
  final _controller = TextEditingController();
  String? _result;

  Future<void> _import() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final lines =
        text.split('\n').where((l) => l.trim().isNotEmpty).toList();
    final entries = <Word>[];
    int failed = 0;

    for (final line in lines) {
      final parts = line.split('\t');
      if (parts.length < 2) {
        failed++;
        continue;
      }
      entries.add(Word(
        word: parts[0].trim(),
        definition: parts[1].trim(),
        phonetic: parts.length > 2 ? parts[2].trim() : null,
      ));
    }

    if (entries.isNotEmpty) {
      await DatabaseHelper.batchInsertWords(entries);
      ref.read(wordListRefreshProvider.notifier).update((s) => s + 1);
    }

    setState(() {
      _result = '导入完成: ${entries.length} 成功, $failed 失败';
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('批量导入单词'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('每行一个单词，格式: 单词[TAB]释义[TAB]音标',
                style: TextStyle(fontSize: 12)),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText: 'apple\t苹果\tˈæpəl\nbook\t书\tbʊk',
              ),
            ),
            if (_result != null) ...[
              const SizedBox(height: 8),
              Text(_result!, style: const TextStyle(color: Colors.green)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: const Text('取消')),
        FilledButton(onPressed: _import, child: const Text('导入')),
      ],
    );
  }
}
