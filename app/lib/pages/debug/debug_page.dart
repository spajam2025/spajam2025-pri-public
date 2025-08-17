import 'package:app/components/snackbar_manager.dart';
import 'package:app/notifiers/auth_notifier.dart';
import 'package:app/pages/debug/debug_page_controller.dart';
import 'package:app/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DebugPage extends ConsumerWidget {
  const DebugPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final authNotifier = ref.read(authNotifierProvider.notifier);
    final debugController = ref.read(debugPageControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('デバッグページ'),
        actions: [
          IconButton(
            onPressed: () async {
              await authNotifier.signOut();
            },
            icon: const Icon(Icons.logout),
            tooltip: 'ログアウト',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '認証ステータス',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('ログイン: ${authState.isLoggedIn ? 'はい' : 'いいえ'}'),
                    Text('読み込み中: ${authState.isLoading ? 'はい' : 'いいえ'}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (authState.user != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ユーザー情報',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('UID: ${authState.user!.uid}'),
                      Text('メール: ${authState.user!.email ?? 'N/A'}'),
                      Text(
                        'メール確認済み: ${authState.user!.emailVerified ? 'はい' : 'いいえ'}',
                      ),
                      Text(
                        '作成日時: ${authState.user!.metadata.creationTime?.toString() ?? 'N/A'}',
                      ),
                      Text(
                        '最終サインイン: ${authState.user!.metadata.lastSignInTime?.toString() ?? 'N/A'}',
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'API テスト',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () async {
                        try {
                          final result = await debugController.checkHealth();
                          SnackBarManager.showSuccess(
                            message: 'ヘルスチェック成功: $result',
                          );
                        } catch (e) {
                          SnackBarManager.showError(message: 'ヘルスチェック失敗: $e');
                        }
                      },
                      child: const Text('ヘルスチェック (JWT検証)'),
                    ),
                  ],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                context.pushNamed(
                  Routes.sample.name,
                  pathParameters: {'id': '1'},
                );
              },
              child: const Text('サンプルページに遷移'),
            ),
          ],
        ),
      ),
    );
  }
}
