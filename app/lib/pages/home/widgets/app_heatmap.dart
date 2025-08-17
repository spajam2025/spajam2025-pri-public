import 'package:flutter/material.dart';

class AppHeatmap extends StatefulWidget {
  final Map<DateTime, double> data;
  final DateTime? startDate;
  final DateTime? endDate;

  const AppHeatmap({
    super.key,
    required this.data,
    this.startDate,
    this.endDate,
  });

  @override
  State<AppHeatmap> createState() => _AppHeatmapState();
}

class _AppHeatmapState extends State<AppHeatmap> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final end = widget.endDate ?? DateTime.now();
    final start = widget.startDate ?? end.subtract(const Duration(days: 365));

    final weeks = _generateWeeks(start, end);

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWeekdayLabels(),
          const SizedBox(width: 4),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: weeks.map((week) => _buildWeekColumn(week)).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayLabels() {
    final weekdays = ['日', '月', '火', '水', '木', '金', '土'];
    return Column(
      children: weekdays
          .map(
            (day) => Container(
              height: 28,
              margin: const EdgeInsets.symmetric(vertical: 1),
              child: Text(
                day,
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildWeekColumn(List<DateTime?> week) {
    return Column(
      children: week.map((date) {
        if (date == null) {
          return Container(
            width: 28,
            height: 28,
            margin: const EdgeInsets.all(1),
          );
        }

        final value = widget.data[_normalizeDate(date)] ?? 0;
        final color = _getColorForValue(value);

        return Tooltip(
          message: '${date.year}/${date.month}/${date.day}\n値: $value',
          child: Container(
            width: 28,
            height: 28,
            margin: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }).toList(),
    );
  }

  List<List<DateTime?>> _generateWeeks(DateTime start, DateTime end) {
    final weeks = <List<DateTime?>>[];
    var currentDate = start;

    while (currentDate.isBefore(end) || currentDate.isAtSameMomentAs(end)) {
      final week = <DateTime?>[];

      final startOfWeek = currentDate.weekday == DateTime.sunday
          ? currentDate
          : currentDate.subtract(Duration(days: currentDate.weekday));

      for (int i = 0; i < 7; i++) {
        final date = startOfWeek.add(Duration(days: i));
        if (date.isAfter(end)) {
          week.add(null);
        } else if (date.isBefore(start)) {
          week.add(null);
        } else {
          week.add(date);
        }
      }

      weeks.add(week);
      currentDate = startOfWeek.add(const Duration(days: 7));
    }

    return weeks;
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  Color _getColorForValue(double value) {
    if (value == 0) {
      return Colors.grey.shade200;
    } else if (value == 1) {
      return Colors.red.shade200;
    } else if (value == 2) {
      return Colors.red.shade400;
    } else {
      return Colors.red.shade600;
    }
  }
}
