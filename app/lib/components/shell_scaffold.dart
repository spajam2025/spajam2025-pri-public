import 'package:app/components/app_drawer.dart';
import 'package:app/components/show_register_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ShellScaffold extends StatelessWidget {
  const ShellScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      drawer: const AppDrawer(),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard),
            label: 'Ranking',
          ),
          // BottomNavigationBarItem(icon: Icon(Icons.stars), label: 'Gacha'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Recruit'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await showRegisterBottomSheet(context);
        },
        child: Icon(Icons.fitness_center),
      ),
    );
  }
}
