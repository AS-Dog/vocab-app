import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class MasteredProgressCard extends StatelessWidget {
  final int total;
  final int mastered;
  final int learning;
  final int newWords;

  const MasteredProgressCard({
    super.key,
    required this.total,
    required this.mastered,
    required this.learning,
    required this.newWords,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('掌握进度', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            if (total > 0)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 24,
                  child: Row(
                    children: [
                      if (mastered > 0)
                        Expanded(
                          flex: mastered,
                          child: Container(color: AppColors.mastered),
                        ),
                      if (learning > 0)
                        Expanded(
                          flex: learning,
                          child: Container(color: AppColors.learning),
                        ),
                      if (newWords > 0)
                        Expanded(
                          flex: newWords,
                          child: Container(color: AppColors.newWord),
                        ),
                    ],
                  ),
                ),
              )
            else
              const LinearProgressIndicator(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Legend(color: AppColors.mastered, label: '已掌握', count: mastered),
                _Legend(color: AppColors.learning, label: '学习中', count: learning),
                _Legend(color: AppColors.newWord, label: '新词', count: newWords),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  final int count;

  const _Legend({
    required this.color,
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text('$label $count', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
