import 'package:flutter/material.dart';

class SamplePage extends StatelessWidget {
  const SamplePage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sample Page')),
      body: Center(child: Text('ID: $id')),
    );
  }
}

// Start Generation Here
