import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PayNic Test',
      home: const TestScreen(),
    );
  }
}

class TestScreen extends StatelessWidget {
  const TestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PayNic - Test'),
        backgroundColor: const Color(0xFF71DD43),
      ),
      body: const Center(
        child: Text(
          'Aplicación funcionando correctamente',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}
