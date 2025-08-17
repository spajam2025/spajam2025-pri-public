import 'package:app/components/snackbar_manager.dart';
import 'package:app/pages/recruit/components/datetime_section.dart';
import 'package:app/pages/recruit/components/description_field.dart';
import 'package:app/pages/recruit/components/location_fields.dart';
import 'package:app/pages/recruit/components/submit_button.dart';
import 'package:app/pages/recruit/components/title_field.dart';
import 'package:app/pages/recruit/recruit_page_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class RecruitPostPage extends HookConsumerWidget {
  const RecruitPostPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recruitControllerProvider);

    final formKey = useMemoized(() => GlobalKey<FormState>());

    final titleCtrl = useTextEditingController();
    final descCtrl = useTextEditingController();
    final latCtrl = useTextEditingController();
    final longCtrl = useTextEditingController();

    final dates = useState<Set<DateTime>>({});

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    if (state.errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        SnackBarManager.showError(message: state.errorMessage!);
      });
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 247, 227, 232),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TitleField(controller: titleCtrl),
                  const SizedBox(height: 12),

                  DescriptionField(controller: descCtrl),
                  const SizedBox(height: 12),

                  LocationFields(
                    latController: latCtrl,
                    longController: longCtrl,
                  ),
                  const SizedBox(height: 16),

                  DateTimeSection(
                    dates: dates,
                    onAddDate: () async {
                      final dateTime = await ref
                          .read(recruitControllerProvider.notifier)
                          .pickDateTime(context);
                      if (dateTime != null) {
                        dates.value = {...dates.value, dateTime};
                      }
                    },
                  ),
                  const SizedBox(height: 20),

                  SubmitButton(
                    formKey: formKey,
                    dates: dates,
                    titleCtrl: titleCtrl,
                    descCtrl: descCtrl,
                    latCtrl: latCtrl,
                    longCtrl: longCtrl,
                    onSubmit: (input) async {
                      await ref
                          .read(recruitControllerProvider.notifier)
                          .postRecruit(input);
                      SnackBarManager.showSuccess(message: '募集を投稿しました');
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}