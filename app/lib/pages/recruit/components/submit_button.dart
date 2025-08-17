import 'package:app/models/recruit_model.dart';
import 'package:flutter/material.dart';

class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.formKey,
    required this.dates,
    required this.titleCtrl,
    required this.descCtrl,
    required this.latCtrl,
    required this.longCtrl,
    required this.onSubmit,
  });
  final GlobalKey<FormState> formKey;
  final ValueNotifier<Set<DateTime>> dates;
  final TextEditingController titleCtrl;
  final TextEditingController descCtrl;
  final TextEditingController latCtrl;
  final TextEditingController longCtrl;
  final Future<void> Function(RecruitRequest) onSubmit;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      icon: const Icon(Icons.send),
      label: const Text('募集する'),
      onPressed: () async {
        if (!(formKey.currentState?.validate() ?? false)) return;
        if (dates.value.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('候補日時を1つ以上追加してください')),
          );
          return;
        }
        final lat = double.parse(latCtrl.text.trim());
        final long = double.parse(longCtrl.text.trim());

        final input = RecruitRequest(
          title: titleCtrl.text.trim(),
          description: descCtrl.text.trim(),
          dates: List<DateTime>.from(dates.value),
          lat: lat,
          long: long,
        );
        await onSubmit(input);
      },
    );
  }
}