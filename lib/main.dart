import 'package:flutter/material.dart';
import 'razr_flip.dart';

void main() => runApp(const RetroMotionApp());

class RetroMotionApp extends StatelessWidget {
  const RetroMotionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'RetroMotion',
      debugShowCheckedModeBanner: false,
      home: RazrScreen(),
    );
  }
}

class RazrScreen extends StatelessWidget {
  const RazrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: RazrFlip(),
        ),
      ),
    );
  }
}
