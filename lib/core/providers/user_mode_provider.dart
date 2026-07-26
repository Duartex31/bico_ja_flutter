import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/enums.dart';

/// Estado global do Modo Cliente/Prestador — a mudança arquitetural
/// central desta sprint: uma única conta, um único app, alternando
/// entre dois conjuntos de telas/navegação. Persistido via
/// `SharedPreferences`, mesmo padrão de `appModeProvider`.
///
/// Sempre inicia em `cliente` (regra explícita: "todo usuário sempre
/// inicia utilizando o aplicativo como Cliente"). A troca para
/// `prestador` só deve ser exposta na UI quando
/// `UserProfile.isApprovedProvider` for `true` — este notifier não
/// impõe essa regra sozinho (não tem acesso ao perfil), então
/// `MyProfileScreen`/`HomeHeader` são responsáveis por só oferecer o
/// botão de troca quando aprovado.
class UserModeNotifier extends StateNotifier<UserMode> {
  UserModeNotifier() : super(UserMode.cliente) {
    _restore();
  }

  static const _key = 'user_mode';

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved == null) return;
    state = UserMode.values.firstWhere((m) => m.name == saved, orElse: () => UserMode.cliente);
  }

  Future<void> set(UserMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }

  Future<void> toggle() async {
    await set(state == UserMode.cliente ? UserMode.prestador : UserMode.cliente);
  }
}

final userModeProvider = StateNotifierProvider<UserModeNotifier, UserMode>((ref) => UserModeNotifier());
