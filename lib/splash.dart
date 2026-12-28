import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mitech/theme.dart';
import 'package:mitech/widgets/crow.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/barraNavegacao');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Crow(size: 150, color: AppColors.moss),
            const SizedBox(height: 24),
            Text('M.I. Tech', style: texts.headlineMedium),
            Text('Melhor Idade Tecnológica', style: texts.bodyMedium),
          ],
        ),
      ),
    );
  }
}
