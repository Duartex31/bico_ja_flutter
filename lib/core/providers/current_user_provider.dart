import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/session_repository.dart';

/// Estado global do nome de exibição do usuário logado.
///
/// Único ponto de verdade para a saudação da Home (e qualquer outra
/// tela que precise do nome do usuário) — nunca deve haver um nome
/// fixo no código. Login e cadastro chamam `setName` assim que
/// concluídos, então a Home atualiza automaticamente sem precisar
/// recarregar a tela; o mesmo vale se um usuário diferente logar ou se
/// o nome for editado futuramente numa tela de perfil.
///
/// Fase 2 (API real): `SessionRepository.login`/`register` passam a
/// devolver o nome vindo do backend — este provider não muda.
class CurrentUserNotifier extends StateNotifier<String?> {
  CurrentUserNotifier() : super(null) {
    _restore();
  }

  Future<void> _restore() async {
    final saved = await SessionRepository.instance.getUserName();
    state = saved;
  }

  /// Chamado após login/cadastro bem-sucedidos (e, futuramente, após
  /// edição de perfil) para refletir o nome imediatamente na UI.
  Future<void> setName(String name) async {
    state = name;
    await SessionRepository.instance.setUserName(name);
  }

  /// Chamado no logout — limpa a saudação até o próximo login.
  void clear() {
    state = null;
  }
}

final currentUserProvider = StateNotifierProvider<CurrentUserNotifier, String?>(
  (ref) => CurrentUserNotifier(),
);
