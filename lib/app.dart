import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

/// Widget raiz do app — `MaterialApp.router`, com o fluxo completo
/// Splash → Onboarding → Auth → ModeSelect → Home controlado pelo
/// `appRouter` (go_router).
///
/// Sprint V4.1 (itens 10 e 11): o Modo Escuro e a troca de idioma foram
/// **desativados temporariamente** — o app fica fixo no tema claro e em
/// Português (Brasil). A estrutura de tema escuro/idiomas continua no
/// projeto (`AppTheme.dark`, `localeProvider`), pronta para ser
/// reativada numa próxima sprint, mas não é exposta na UI por ora
/// (Configurações mostra apenas "Em breve").
class BicoJaApp extends ConsumerWidget {
  const BicoJaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Bico Já',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: appRouter,
    );
  }
}
