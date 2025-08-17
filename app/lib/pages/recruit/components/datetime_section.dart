import 'package:app/utils/datetime.dart';
import 'package:flutter/material.dart';

class DateTimeSection extends StatelessWidget {
  const DateTimeSection({
    super.key,
    required this.dates,
    required this.onAddDate,
  });
  final ValueNotifier<Set<DateTime>> dates;
  final Future<void> Function() onAddDate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('候補日時', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (dates.value.isEmpty)
          const Text('まだ候補日時がありません', style: TextStyle(color: Colors.grey)),
        if (dates.value.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final dt in dates.value)
                Chip(
                  label: Text(formatDateTime(dt)),
                  onDeleted: () {
                    dates.value = {...dates.value}..remove(dt);
                  },
                ),
            ],
          ),
        const SizedBox(height: 12),

        OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('候補日時を追加'),
          onPressed: onAddDate,
        ),
      ],
    );
  }
}