import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Idiomas oferecidos em Configurações → Idioma.
enum AppLanguage {
  portuguese(Locale('pt', 'BR'), 'Português (BR)'),
  english(Locale('en', 'US'), 'English (US)'),
  spanish(Locale('es', 'ES'), 'Español');

  const AppLanguage(this.locale, this.label);
  final Locale locale;
  final String label;

  static AppLanguage fromLocale(Locale locale) {
    return AppLanguage.values.firstWhere((l) => l.locale.languageCode == locale.languageCode, orElse: () => AppLanguage.portuguese);
  }
}

/// Estado global do idioma do app — persistido via `SharedPreferences`,
/// mesmo padrão de `themeModeProvider`/`appModeProvider`.
///
/// **Nota de transparência:** este provider liga a infraestrutura de
/// idioma (`MaterialApp.router(locale:)`, `flutter_localizations`,
/// persistência, seletor em Configurações) — o que já traduz
/// automaticamente os widgets nativos do Flutter (seletor de data/hora,
/// textos padrão de diálogos do sistema). A tradução do **texto próprio
/// do app** (rótulos, títulos, mensagens escritos diretamente no
/// código) é um trabalho à parte, maior — hoje todo esse texto
/// continua em português, independentemente do idioma escolhido aqui.
class LocaleNotifier extends StateNotifier<AppLanguage> {
  LocaleNotifier() : super(AppLanguage.portuguese) {
    _restore();
  }

  static const _key = 'app_language';

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved == null) return;
    state = AppLanguage.values.firstWhere((l) => l.name == saved, orElse: () => AppLanguage.portuguese);
  }

  Future<void> set(AppLanguage language) async {
    state = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, language.name);
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, AppLanguage>((ref) => LocaleNotifier());
