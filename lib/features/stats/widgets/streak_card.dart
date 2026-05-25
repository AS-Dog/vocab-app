import 'package:flutter/material.dart';

class StreakCard extends StatelessWidget {
  final int currentStreak;
  final int longestStreak;
  final int todayMinutes;

  const StreakCard({
    super.key,
    required this.currentStreak,
    required this.longestStreak,
    required this.todayMinutes,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _Item(
              icon: Icons.local_fire_department,
              value: '$currentStreak',
              label: '连续天数',
              color: Colors.orange,
            ),
            _Item(
              icon: Icons.emoji_events,
              value: '$longestStreak',
              label: '最长记录',
              color: Colors.amber,
            ),
            _Item(
              icon: Icons.timer,
              value: '$todayMinutes',
              label: '今日分钟',
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _Item({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                )),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
