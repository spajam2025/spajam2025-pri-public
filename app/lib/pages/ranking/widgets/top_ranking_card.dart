import 'package:flutter/material.dart';

class TopRankingCard extends StatelessWidget {
  const TopRankingCard({
    super.key,
    required this.rank,
    required this.userId,
    required this.score,
    required this.isCurrentUser,
  });

  final int rank;
  final String userId;
  final int score;
  final bool isCurrentUser;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    // ランクに応じた色とアイコン
    final (Color bgColor, Color iconColor, IconData icon, double iconSize) = switch (rank) {
      1 => (
          const Color(0xFFFFD700).withValues(alpha: 0.4),
          const Color(0xFFFFD700),
          Icons.emoji_events,
          40,
        ),
      2 => (
          const Color(0xFFC0C0C0).withValues(alpha: 0.35),
          const Color(0xFFC0C0C0),
          Icons.workspace_premium,
          36,
        ),
      3 => (
          const Color(0xFFCD7F32).withValues(alpha: 0.35),
          const Color(0xFFCD7F32),
          Icons.military_tech,
          32,
        ),
      _ => (
          colorScheme.surface,
          colorScheme.primary,
          Icons.star,
          28,
        ),
    };

    String shortUid = userId.length > 8 ? '${userId.substring(0, 8)}…' : userId;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        elevation: rank == 1 ? 8 : rank == 2 ? 6 : 4,
        color: isCurrentUser ? colorScheme.primary.withValues(alpha: 0.3) : bgColor,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: isCurrentUser
                ? Border.all(color: colorScheme.primary, width: 2)
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // ランクアイコン
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: iconColor.withValues(alpha: 0.3),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        color: iconColor,
                        size: iconSize,
                      ),
                      if (rank == 1)
                        const Icon(
                          Icons.star,
                          color: Color(0xFFFFD700),
                          size: 16,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // ユーザー情報
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '$rank位',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          if (isCurrentUser) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'あなた',
                                style: TextStyle(
                                  color: colorScheme.onPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        shortUid,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                    ],
                  ),
                ),
                // スコア
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      score.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      'pt',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}