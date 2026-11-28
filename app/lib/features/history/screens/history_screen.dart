import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      // TODO(FR-22, FR-23): list grouped by day, search and filters
      body: const Center(child: Text('History')),
    );
  }
}
