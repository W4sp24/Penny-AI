import 'package:flutter/material.dart';

import '../widgets/temp_screen_links.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      // TODO(FR-20, FR-21): monthly totals, category chart, budget alerts
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          // TEMPORARY: buttons to open screens 4–6. Safe to delete.
          TempScreenLinks(),
        ],
      ),
    );
  }
}
