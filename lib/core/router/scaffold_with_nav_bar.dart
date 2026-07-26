import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_mode_provider.dart';
import '../../core/providers/user_mode_provider.dart';
import '../../data/repositories/repositories.dart';
import '../../shared/widgets/bottom_nav.dart';

/// Casca visual das 5 abas principais — usada como `builder` do
/// `StatefulShellRoute.indexedStack`. Cada branch mantém seu próprio
/// stack de navegação preservado ao trocar de aba (estado do scroll,
/// etc.), exatamente como o `IndexedStack` do protótipo original faria.
///
/// Esta é a **única** instância de `Scaffold` que define
/// `bottomNavigationBar` para as 5 abas — cada tela de aba tem seu
/// próprio `Scaffold` só para `appBar`/`body`, e NENHUMA delas deve
/// declarar `bottomNavigationBar` — isso garante que a barra apareça
/// exatamente uma vez, sempre no rodapé, em qualquer aba e em qualquer
/// modo (Cliente/Prestador).
///
/// `ConsumerWidget` porque a cor ativa e o conjunto de abas mudam
/// conforme `appMode` e `userModeProvider` (a reorganização de
/// arquitetura desta sprint).
class ScaffoldWithNavBar extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const ScaffoldWithNavBar({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appMode = ref.watch(appModeProvider);
    final userMode = ref.watch(userModeProvider);
    final unreadChatCount = ChatRepository.instance.unreadCount;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavWidget(
        active: MainTab.values[navigationShell.currentIndex],
        appMode: appMode,
        userMode: userMode,
        unreadChatCount: unreadChatCount,
        onChange: (tab) => navigationShell.goBranch(
          MainTab.values.indexOf(tab),
          // Se já estiver na aba, volta para a raiz dela (comportamento
          // padrão de apps mobile ao tocar de novo no ícone ativo).
          initialLocation: MainTab.values.indexOf(tab) == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
