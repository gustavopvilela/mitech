import 'package:flutter/material.dart';

/// Aviso curto no pé da tela. Fica 6 segundos, para dar tempo de ler.
SnackBar appSnackBar(String message, {VoidCallback? onUndo}) {
  return SnackBar(
    duration: const Duration(seconds: 6),
    persist: false,
    content: Text(message),
    action: onUndo == null
        ? null
        : SnackBarAction(label: 'Desfazer', onPressed: onUndo),
  );
}
