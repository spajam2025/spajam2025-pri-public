import 'package:app/notifiers/auth_notifier.dart';
import 'package:app/pages/ranking/ranking_page_controller.dart';
import 'package:app/pages/ranking/widgets/ranking_row.dart';
import 'package:app/pages/ranking/widgets/top_ranking_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class RankingPage extends HookConsumerWidget {
  const RankingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncScores = ref.watch(latestScoresProvider);
    final currentUserId = ref.watch(authNotifierProvider).user?.uid;
    final animationController = useAnimationController(
      duration: const Duration(milliseconds: 2000),
    );
    final scrollController = useScrollController();

    useEffect(() {
      animationController.forward();
      return null;
    }, []);

    return Column(
      children: [
        AppBar(title: const Text('Ranking')),
        Expanded(
          child: asyncScores.when(
            data: (scores) {
              if (scores.isEmpty) {
                return const Center(child: Text('まだスコアがありません'));
              }

              final top3 = scores.take(3).toList();
              final others = scores.skip(3).toList();
              
              // 自分の順位を見つける
              int? userRankIndex;
              for (int i = 0; i < scores.length; i++) {
                if (scores[i].userId == currentUserId) {
                  userRankIndex = i;
                  break;
                }
              }

              // 自分の位置へスクロール（アニメーション後）
              if (userRankIndex != null && userRankIndex > 2) {
                Future.delayed(const Duration(milliseconds: 1500), () {
                  if (scrollController.hasClients) {
                    final itemHeight = 72.0; // ListTileの推定高さ
                    final topCardsHeight = 280.0; // Top3カードの推定高さ
                    final scrollPosition = topCardsHeight + (userRankIndex! - 3) * itemHeight;
                    scrollController.animateTo(
                      scrollPosition,
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                    );
                  }
                });
              }

              return CustomScrollView(
                controller: scrollController,
                slivers: [
                  // Top 3 rankings
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final s = top3[index];
                        final rank = index + 1;
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(-1.0, 0.0),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: animationController,
                              curve: Interval(
                                index * 0.1,
                                0.5 + index * 0.1,
                                curve: Curves.easeOutCubic,
                              ),
                            ),
                          ),
                          child: FadeTransition(
                            opacity: Tween<double>(
                              begin: 0.0,
                              end: 1.0,
                            ).animate(
                              CurvedAnimation(
                                parent: animationController,
                                curve: Interval(
                                  index * 0.1,
                                  0.5 + index * 0.1,
                                  curve: Curves.easeOut,
                                ),
                              ),
                            ),
                            child: TopRankingCard(
                              rank: rank,
                              userId: s.userId,
                              score: s.giraScore,
                              isCurrentUser: s.userId == currentUserId,
                            ),
                          ),
                        );
                      },
                      childCount: top3.length,
                    ),
                  ),
                  // 区切り線
                  if (others.isNotEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(thickness: 2),
                      ),
                    ),
                  // Others
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final s = others[index];
                        final rank = index + 4;
                        final animationIndex = index + 3;
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(-1.0, 0.0),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: animationController,
                              curve: Interval(
                                (0.3 + animationIndex * 0.02).clamp(0.0, 0.9),
                                (0.5 + animationIndex * 0.02).clamp(0.0, 1.0),
                                curve: Curves.easeOutCubic,
                              ),
                            ),
                          ),
                          child: FadeTransition(
                            opacity: Tween<double>(
                              begin: 0.0,
                              end: 1.0,
                            ).animate(
                              CurvedAnimation(
                                parent: animationController,
                                curve: Interval(
                                  (0.3 + animationIndex * 0.02).clamp(0.0, 0.9),
                                  (0.5 + animationIndex * 0.02).clamp(0.0, 1.0),
                                  curve: Curves.easeOut,
                                ),
                              ),
                            ),
                            child: Column(
                              children: [
                                RankingRow(
                                  rank: rank,
                                  userId: s.userId,
                                  score: s.giraScore,
                                  isCurrentUser: s.userId == currentUserId,
                                ),
                                if (index < others.length - 1) const Divider(height: 1),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: others.length,
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('読み込みに失敗しました\n$e')),
          ),
        ),
      ],
    );
  }
}
