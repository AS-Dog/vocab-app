import 'package:flutter/material.dart';
import '../../../data/database/models.dart';

class WordCardTile extends StatelessWidget {
  final Word word;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const WordCardTile({
    super.key,
    required this.word,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('word_${word.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        return await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                title: const Text('删除单词'),
                content: Text('确定要删除 "${word.word}" 吗？'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('取消')),
                  TextButton(
                    onPressed: () => Navigator.pop(c, true),
                    child:
                        const Text('删除', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ) ??
            false;
      },
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.red),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          onTap: onTap,
          title: Row(
            children: [
              Text(word.word,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              if (word.partOfSpeech != null) ...[
                const SizedBox(width: 8),
                Text(word.partOfSpeech!,
                    style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.outline)),
              ],
            ],
          ),
          subtitle: Text(
            word.definition,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
