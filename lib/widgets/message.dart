import 'package:flutter/material.dart';
import 'package:mitech/theme.dart';
import 'package:mitech/widgets/crow.dart';

/// Aviso que ocupa a tela, com um botão quando há algo a fazer.
class Message extends StatelessWidget {
  final String text;
  final String buttonLabel;
  final VoidCallback? onPressed;

  const Message(
    this.text, {
    super.key,
    this.buttonLabel = 'Tentar novamente',
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Crow(size: 96, color: AppColors.moss),
            const SizedBox(height: 24),
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (onPressed != null) ...[
              const SizedBox(height: 24),
              FilledButton(onPressed: onPressed, child: Text(buttonLabel)),
            ],
          ],
        ),
      ),
    );
  }
}
