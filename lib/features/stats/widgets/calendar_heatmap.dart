import 'package:flutter/material.dart';
import '../providers/stats_provider.dart';

class CalendarHeatmap extends StatelessWidget {
  final List<DailyActivity> activities;

  const CalendarHeatmap({super.key, required this.activities});

  Color _getColor(int count) {
    if (count == 0) return const Color(0xFFEBEDF0);
    if (count <= 2) return const Color(0xFF9BE9A8);
    if (count <= 5) return const Color(0xFF40C463);
    if (count <= 10) return const Color(0xFF30A14E);
    return const Color(0xFF216E39);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final cellSize = (constraints.maxWidth - 6 * 4) / 7;
      return SizedBox(
        height: cellSize * 26 + 6 * 25,
        child: Wrap(
          spacing: 4,
          runSpacing: 4,
          children: activities.map((a) {
            return Container(
              width: cellSize,
              height: cellSize,
              decoration: BoxDecoration(
                color: _getColor(a.count),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }).toList(),
        ),
      );
    });
  }
}
