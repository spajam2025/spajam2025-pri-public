import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class GachaPage extends HookConsumerWidget {
  const GachaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        AppBar(title: const Text('Gacha')),
        const Expanded(child: Center(child: Text('Gacha Page'))),
      ],
    );
  }
}
