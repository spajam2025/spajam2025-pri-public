import 'package:app/components/app_drawer.dart';
import 'package:app/models/category_name.dart';
import 'package:app/pages/home/widgets/app_heatmap.dart';
import 'package:app/pages/home/widgets/app_graph.dart';
import 'package:app/pages/home/widgets/image_viewer_dialog.dart';
import 'package:app/pages/home/home_page_controller.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class HomePage extends HookConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homePageProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'ギラスコア：${state.latestScore}pt',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: '継続'),
              Tab(text: '進歩'),
              Tab(text: 'スコア'),
            ],
          ),
        ),
        drawer: const AppDrawer(),
        body: Column(
          children: [
            SizedBox(
              height: 250,
              child: TabBarView(
                children: [
                  AppHeatmap(data: state.heatmapData),
                  AppGraph(data: state.graphData, yLabel: '重量 (kg)'),
                  AppGraph(data: state.scoreGraphData, yLabel: 'スコア'),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  ...() {
                    final widgets = <Widget>[];
                    int? previousMonth;

                    for (final r in state.userTrainingRecords) {
                      final currentMonth = r.trainedAt.month;

                      if (previousMonth != currentMonth) {
                        widgets.add(
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8.0,
                              ),
                              child: Text(
                                '$currentMonth月',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                          ),
                        );
                        previousMonth = currentMonth;
                      }

                      widgets.add(
                        ListTile(
                          onTap: () {
                            if (r.imageUrls.isNotEmpty) {
                              showDialog(
                                context: context,
                                builder: (context) => ImageViewerDialog(
                                  imageUrls: r.imageUrls,
                                ),
                              );
                            }
                          },
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Theme.of(
                                context,
                              ).colorScheme.primaryContainer,
                            ),
                            child: Center(
                              child: Text(
                                r.trainedAt.day.toString(),
                                style: Theme.of(context).textTheme.titleLarge,
                                maxLines: 1,
                              ),
                            ),
                          ),
                          title: Text(
                            r.trainingContent,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: Text(
                            '${CategoryName.displayName(r.categoryName)} | ${r.weight.toString()}kg',
                          ),
                          trailing: r.isJointTraining
                              ? Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.people,
                                      size: 32,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                    Text('合トレ！'),
                                  ],
                                )
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.person, size: 32),
                                    Text('個人トレ！'),
                                  ],
                                ),
                        ),
                      );
                    }
                    return widgets;
                  }(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
