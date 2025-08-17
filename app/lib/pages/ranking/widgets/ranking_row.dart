import 'package:flutter/material.dart';

class RankingRow extends StatelessWidget {
  const RankingRow({
    super.key,
    required this.rank,
    required this.userId,
    required this.score,
    this.isCurrentUser = false,
  });

  final int rank;
  final String userId;
  final int score;
  final bool isCurrentUser;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    String shortUid = userId.length > 8 ? '${userId.substring(0, 8)}…' : userId;
    
    return Container(
      color: isCurrentUser ? colorScheme.primary.withValues(alpha: 0.1) : null,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isCurrentUser 
              ? colorScheme.primary 
              : colorScheme.surfaceContainerHighest,
          foregroundColor: isCurrentUser 
              ? colorScheme.onPrimary 
              : colorScheme.onSurface,
          child: Text(rank.toString()),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                shortUid,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isCurrentUser ? colorScheme.primary : null,
                ),
                overflow: TextOverflow.ellipsis,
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
        trailing: Text(
          '${score.toStringAsFixed(1)} pt',
          style: TextStyle(
            fontSize: 16,
            fontWeight: isCurrentUser ? FontWeight.bold : FontWeight.w500,
            color: isCurrentUser ? colorScheme.primary : null,
          ),
        ),
      ),
    );
  }
}
