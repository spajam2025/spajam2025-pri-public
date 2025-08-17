import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../models/category_name.dart';
import '../repositories/api/records.dart';
import '../notifiers/auth_notifier.dart';

Future<void> showRegisterBottomSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) =>
          RegisterBottomSheet(scrollController: scrollController),
    ),
  );
}

final registerBottomSheetViewModelProvider =
    StateNotifierProvider.autoDispose<
      RegisterBottomSheetViewModel,
      RegisterBottomSheetState
    >((ref) => RegisterBottomSheetViewModel(ref));

class RegisterBottomSheetViewModel
    extends StateNotifier<RegisterBottomSheetState> {
  RegisterBottomSheetViewModel(this.ref)
    : super(RegisterBottomSheetState.initial());

  final Ref ref;

  void updateCategoryName(CategoryName categoryName) {
    state = state.copyWith(categoryName: categoryName);
  }

  void updateTrainingContent(String trainingContent) {
    state = state.copyWith(trainingContent: trainingContent);
  }

  void updateWeight(int weight) {
    state = state.copyWith(weight: weight);
  }

  void updateIsJointTraining(bool isJointTraining) {
    state = state.copyWith(isJointTraining: isJointTraining);
  }

  void updateTrainedAt(DateTime trainedAt) {
    state = state.copyWith(trainedAt: trainedAt);
  }

  Future<void> pickImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage(
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    
    if (pickedFiles.isNotEmpty) {
      final currentImages = List<File>.from(state.images);
      final newImages = pickedFiles.map((file) => File(file.path)).toList();
      
      final combinedImages = [...currentImages, ...newImages];
      if (combinedImages.length > 4) {
        combinedImages.removeRange(4, combinedImages.length);
      }
      
      state = state.copyWith(images: combinedImages);
    }
  }

  void removeImage(int index) {
    final images = List<File>.from(state.images);
    images.removeAt(index);
    state = state.copyWith(images: images);
  }

  Future<List<String>> _convertImagesToBase64(List<File> images) async {
    final List<String> base64Images = [];
    for (final image in images) {
      final bytes = await image.readAsBytes();
      final base64String = base64Encode(bytes);
      base64Images.add(base64String);
    }
    return base64Images;
  }

  Future<void> submit() async {
    final authState = ref.read(authNotifierProvider);
    final userId = authState.user?.uid;

    if (userId == null) {
      state = state.copyWith(isLoading: false, errorMessage: 'ユーザーがログインしていません');
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final repository = RecordsRepository(userId: userId);
      final imagesBase64 = await _convertImagesToBase64(state.images);
      final request = CreateRecordRequest(
        categoryName: state.categoryName.name,
        trainingContent: state.trainingContent,
        weight: state.weight,
        isJointTraining: state.isJointTraining,
        trainedAt: state.trainedAt,
        imagesBase64: imagesBase64,
      );

      await repository.create(request);
      state = state.copyWith(isLoading: false, isSuccess: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'エラーが発生しました: $e');
    }
  }
}

class RegisterBottomSheetState {
  final CategoryName categoryName;
  final String trainingContent;
  final int weight;
  final bool isJointTraining;
  final DateTime trainedAt;
  final List<File> images;
  final bool isLoading;
  final String? errorMessage;
  final bool isSuccess;

  const RegisterBottomSheetState({
    required this.categoryName,
    required this.trainingContent,
    required this.weight,
    required this.isJointTraining,
    required this.trainedAt,
    required this.images,
    this.isLoading = false,
    this.errorMessage,
    this.isSuccess = false,
  });

  factory RegisterBottomSheetState.initial() {
    return RegisterBottomSheetState(
      categoryName: CategoryName.benchPress,
      trainingContent: '',
      weight: 0,
      isJointTraining: false,
      trainedAt: DateTime.now(),
      images: [],
      isLoading: false,
      errorMessage: null,
      isSuccess: false,
    );
  }

  RegisterBottomSheetState copyWith({
    CategoryName? categoryName,
    String? trainingContent,
    int? weight,
    bool? isJointTraining,
    DateTime? trainedAt,
    List<File>? images,
    bool? isLoading,
    String? errorMessage,
    bool? isSuccess,
  }) {
    return RegisterBottomSheetState(
      categoryName: categoryName ?? this.categoryName,
      trainingContent: trainingContent ?? this.trainingContent,
      weight: weight ?? this.weight,
      isJointTraining: isJointTraining ?? this.isJointTraining,
      trainedAt: trainedAt ?? this.trainedAt,
      images: images ?? this.images,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

class RegisterBottomSheet extends HookConsumerWidget {
  final ScrollController scrollController;

  const RegisterBottomSheet({super.key, required this.scrollController});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registerBottomSheetViewModelProvider);
    final notifier = ref.read(registerBottomSheetViewModelProvider.notifier);
    final weightController = useTextEditingController();

    useEffect(() {
      if (state.isSuccess) {
        Navigator.of(context).pop();
      }
      return null;
    }, [state.isSuccess]);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      child: SingleChildScrollView(
        controller: scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            Center(
              child: Text(
                '筋トレ記録',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 24),

            Text('カテゴリー', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<CategoryName>(
              value: state.categoryName,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              items: CategoryName.values.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(CategoryName.displayName(category)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  notifier.updateCategoryName(value);
                }
              },
            ),
            const SizedBox(height: 16),

            Text('トレーニング内容', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'トレーニング内容を入力',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: notifier.updateTrainingContent,
            ),
            const SizedBox(height: 16),

            Text('重量 (kg)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              controller: weightController,
              keyboardType: TextInputType.number,
              onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: '0',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: (value) {
                final weight = int.tryParse(value) ?? 0;
                notifier.updateWeight(weight);
              },
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Checkbox(
                  value: state.isJointTraining,
                  onChanged: (value) {
                    if (value != null) {
                      notifier.updateIsJointTraining(value);
                    }
                  },
                ),
                Text(
                  '合同トレーニング',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),

            Text('写真 (最大4枚)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  if (state.images.isNotEmpty)
                    Container(
                      height: 120,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: state.images.length,
                        itemBuilder: (context, index) {
                          return Container(
                            width: 120,
                            height: 120,
                            margin: const EdgeInsets.only(right: 8),
                            child: Stack(
                              children: [
                                Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    image: DecorationImage(
                                      image: FileImage(state.images[index]),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () => notifier.removeImage(index),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.6),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  if (state.images.length < 4)
                    GestureDetector(
                      onTap: () => notifier.pickImages(),
                      child: Container(
                        width: double.infinity,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '写真を追加 (${state.images.length}/4)',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Text('トレーニング日時', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: state.trainedAt,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null && context.mounted) {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(state.trainedAt),
                  );
                  if (time != null) {
                    notifier.updateTrainedAt(
                      DateTime(
                        date.year,
                        date.month,
                        date.day,
                        time.hour,
                        time.minute,
                      ),
                    );
                  }
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${state.trainedAt.year}/${state.trainedAt.month.toString().padLeft(2, '0')}/${state.trainedAt.day.toString().padLeft(2, '0')} ${state.trainedAt.hour.toString().padLeft(2, '0')}:${state.trainedAt.minute.toString().padLeft(2, '0')}',
                    ),
                    const Icon(Icons.calendar_today),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            if (state.errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  state.errorMessage!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: state.isLoading
                    ? null
                    : () async {
                        if (state.trainingContent.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('トレーニング内容を入力してください')),
                          );
                          return;
                        }
                        await notifier.submit();
                      },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: state.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('記録'),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
