import 'package:flutter/material.dart';

class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan receipt')),
      // TODO(FR-10 to FR-14, FR-17): capture, extract, review, fallback
      body: const Center(child: Text('Scan receipt')),
    );
  }
}
