import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

void main() {
  runApp(
    // ProviderScope habilita o Riverpod em todo o app — usaremos para
    // gerenciar o estado de navegação, modo do app, GPS, etc. (Fase 2+).
    const ProviderScope(
      child: BicoJaApp(),
    ),
  );
}
