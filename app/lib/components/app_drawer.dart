import 'package:app/notifiers/auth_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authNotifier = ref.watch(authNotifierProvider.notifier);

    return Drawer(
      child: Column(
        children: [
          const SizedBox(height: 60),
          Text('App Drawer', style: Theme.of(context).textTheme.titleLarge),
          const Divider(),
          ListTile(
            leading: Icon(Icons.logout),
            title: Text('Logout'),
            onTap: () async {
              await authNotifier.signOut();
            },
          ),
          ListTile(
            leading: Icon(Icons.info),
            title: Text('License'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const LicensePage()),
              );
            },
          ),
        ],
      ),
    );
  }
}
