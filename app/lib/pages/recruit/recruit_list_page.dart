import 'package:app/pages/recruit/recruit_page_controller.dart';
import 'package:app/utils/datetime.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class RecruitListPage extends HookConsumerWidget {
  const RecruitListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recruitControllerProvider);
    final controller = ref.read(recruitControllerProvider.notifier);
    final searchController = useTextEditingController();

    useEffect(() {
      // 初回ロード
      Future.microtask(() => controller.loadRecruits());
      return null;
    }, []);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // 検索バー
          TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: '募集を検索...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  searchController.clear();
                  controller.loadRecruits(); // 全データを再読み込み
                },
              ),
            ),
            onSubmitted: (value) {
              if (value.trim().isEmpty) {
                controller.loadRecruits();
              } else {
                controller.searchRecruits(keyword: value.trim());
              }
            },
          ),
          const SizedBox(height: 16),

          // ローディング表示
          if (state.isLoading)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (state.errorMessage != null)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red[300],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.errorMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.red[600],
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => controller.loadRecruits(),
                      child: const Text('再試行'),
                    ),
                  ],
                ),
              ),
            )
          else if (state.recruits.isEmpty)
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      '募集がありません',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            // 募集一覧
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => controller.loadRecruits(),
                child: ListView.builder(
                  itemCount: state.recruits.length,
                  itemBuilder: (context, index) {
                    final recruit = state.recruits[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              recruit.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              recruit.description,
                              style: Theme.of(context).textTheme.bodyMedium,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '緯度: ${recruit.lat.toStringAsFixed(3)}, 経度: ${recruit.long.toStringAsFixed(3)}',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.schedule,
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    recruit.dates.isNotEmpty
                                        ? '候補日時: ${recruit.dates.map((d) => formatDateTime(d)).join(', ')}'
                                        : '候補日時なし',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '投稿日: ${formatDateTime(recruit.createdAt)}',
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}