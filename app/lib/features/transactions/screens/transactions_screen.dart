import 'package:flutter/material.dart';

class TransactionScreen extends StatelessWidget {
  const TransactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add transaction')),
      // TODO(FR-06 to FR-09): add/edit/delete, fx conversion, categories
      body: const Center(child: Text('Add transaction')),
    );
  }
}
