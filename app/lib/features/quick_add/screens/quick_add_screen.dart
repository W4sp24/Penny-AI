import 'package:flutter/material.dart';

class QuickAddScreen extends StatelessWidget {
  const QuickAddScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quick add')),
      // TODO(FR-15, FR-16, FR-17): sentence to pre-filled form
      body: const Center(child: Text('Quick add')),
    );
  }
}
