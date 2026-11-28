import 'package:flutter/material.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      // TODO(FR-24, FR-25): monthly report, PDF/CSV export
      body: const Center(child: Text('Reports')),
    );
  }
}
