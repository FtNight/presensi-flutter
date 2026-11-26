import 'package:flutter/material.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Presensi'),
      ),
      body: const Center(
        child: Text(
          'Halaman Login (Placeholder)',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
