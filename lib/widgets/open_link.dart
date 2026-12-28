import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Abre o link dentro do app e avisa o usuário se não for possível.
Future<void> openLink(BuildContext context, String? link) async {
  bool opened = false;

  try {
    opened = link != null &&
        await launchUrl(Uri.parse(link), mode: LaunchMode.inAppWebView);
  } catch (_) {
    // tratado abaixo, junto com os outros casos em que o link não abre
  }

  if (opened || !context.mounted) return;

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Erro ao carregar.'),
        content: const Text('Tente novamente mais tarde.'),
        actions: [
          TextButton(
            child: const Text('OK'),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      );
    },
  );
}
