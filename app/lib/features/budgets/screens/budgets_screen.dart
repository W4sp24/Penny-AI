import 'package:flutter/material.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Budgets')),
      // TODO(FR-19): overall and per-category monthly limits
      body: const Center(child: Text('Budgets')),
    );
  }
}
