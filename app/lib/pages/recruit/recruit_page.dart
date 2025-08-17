import 'package:app/pages/recruit/recruit_list_page.dart';
import 'package:app/pages/recruit/recruit_post_page.dart';
import 'package:app/pages/recruit/recruit_search_page.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class RecruitPage extends HookConsumerWidget {
  const RecruitPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Recruit'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.list), text: '一覧'),
              Tab(icon: Icon(Icons.search), text: '検索'),
              Tab(icon: Icon(Icons.add), text: '投稿'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [RecruitListPage(), RecruitSearchPage(), RecruitPostPage()],
        ),
      ),
    );
  }
}
