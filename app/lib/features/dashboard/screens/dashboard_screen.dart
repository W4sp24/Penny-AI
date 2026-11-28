import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      // TODO(FR-20, FR-21): monthly totals, category chart, budget alerts
      body: const Center(child: Text('Dashboard')),
    );
  }
}
