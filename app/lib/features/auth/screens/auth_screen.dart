import 'package:flutter/material.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      // TODO(FR-01 to FR-05): email/Google sign-in, reset password, base currency
      body: const Center(child: Text('Sign in')),
    );
  }
}
