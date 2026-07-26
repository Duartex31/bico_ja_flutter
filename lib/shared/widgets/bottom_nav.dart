import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/enums.dart';

/// As 5 posições (slots) da barra inferior — os MESMOS 5 slots/rotas
/// existem nos dois modos (Cliente/Prestador); o que muda é qual tela
/// cada slot renderiza e qual ícone/rótulo aparece (ver `_clienteTabs`/
/// `_prestadorTabs` abaixo e os builders mode-aware em `app_router.dart`).
enum MainTab { home, search, chats, wallet, myProfile }

/// Barra de navegação inferior — usa o `BottomNavigationBar` **nativo**
/// do Flutter (sem `Stack`/`Positioned`, sem altura fixa — ver histórico
/// de bugs de overflow já corrigidos). Agora também é **mode-aware**:
/// no Modo Cliente mostra Início/Buscar/Mensagens/Serviços/Perfil; no
/// Modo Prestador mostra Início/Solicitações/Mensagens/Carteira/Perfil
/// — a reorganização de arquitetura desta sprint (uma conta, duas
/// experiências).
class BottomNavWidget extends StatelessWidget {
  final MainTab active;
  final ValueChanged<MainTab> onChange;
  final AppMode appMode;
  final UserMode userMode;

  /// Total de mensagens não lidas — mostra o badge na aba "Mensagens"
  /// quando > 0.
  final int unreadChatCount;

  const BottomNavWidget({
    super.key,
    required this.active,
    required this.onChange,
    this.appMode = AppMode.presencial,
    this.userMode = UserMode.cliente,
    this.unreadChatCount = 0,
  });

  static const _inactiveColor = Color(0xFF9CA3AF);

  static const _clienteTabs = [
    (tab: MainTab.home, icon: LucideIcons.house, label: 'Início'),
    (tab: MainTab.search, icon: LucideIcons.search, label: 'Buscar'),
    (tab: MainTab.chats, icon: LucideIcons.messageCircle, label: 'Mensagens'),
    (tab: MainTab.wallet, icon: LucideIcons.packageSearch, label: 'Serviços'),
    (tab: MainTab.myProfile, icon: LucideIcons.user, label: 'Perfil'),
  ];

  static const _prestadorTabs = [
    (tab: MainTab.home, icon: LucideIcons.house, label: 'Início'),
    (tab: MainTab.search, icon: LucideIcons.clipboardList, label: 'Solicitações'),
    (tab: MainTab.chats, icon: LucideIcons.messageCircle, label: 'Mensagens'),
    (tab: MainTab.wallet, icon: LucideIcons.wallet, label: 'Carteira'),
    (tab: MainTab.myProfile, icon: LucideIcons.user, label: 'Perfil'),
  ];

  /// Cor do item ativo — muda conforme o modo do app, igual ao original
  /// (`#1652F0` remoto / `#00924A` presencial). No Modo Prestador, o
  /// verde da marca reforça visualmente que a navegação é outra.
  Color get _activeColor {
    if (userMode == UserMode.prestador) return const Color(0xFF00924A);
    return appMode == AppMode.remoto ? const Color(0xFF1652F0) : const Color(0xFF00924A);
  }

  @override
  Widget build(BuildContext context) {
    final tabs = userMode == UserMode.prestador ? _prestadorTabs : _clienteTabs;
    final currentIndex = MainTab.values.indexOf(active);

    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      onTap: (index) => onChange(MainTab.values[index]),
      backgroundColor: Colors.white,
      elevation: 0,
      selectedItemColor: _activeColor,
      unselectedItemColor: _inactiveColor,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      selectedLabelStyle: AppTextStyles.bodySmall.copyWith(fontSize: 10, fontWeight: FontWeight.w700),
      unselectedLabelStyle: AppTextStyles.bodySmall.copyWith(fontSize: 10, fontWeight: FontWeight.w600),
      items: tabs.map((t) {
        final isChats = t.tab == MainTab.chats;
        final showBadge = isChats && unreadChatCount > 0;

        return BottomNavigationBarItem(
          icon: showBadge
              ? Badge(
                  label: Text(unreadChatCount > 9 ? '9+' : '$unreadChatCount'),
                  backgroundColor: const Color(0xFFEF4444),
                  child: Icon(t.icon, size: 21),
                )
              : Icon(t.icon, size: 21),
          label: t.label,
        );
      }).toList(),
    );
  }
}
