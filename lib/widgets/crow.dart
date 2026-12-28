import 'package:flutter/material.dart';

/// O corvo, símbolo do app, em uma cor só.
class Crow extends StatelessWidget {
  final double size;
  final Color color;

  const Crow({super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/corvo.png',
      width: size,
      height: size,
      color: color,
      excludeFromSemantics: true,
    );
  }
}
