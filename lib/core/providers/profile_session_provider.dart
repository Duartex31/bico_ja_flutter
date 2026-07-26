import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/enums.dart';
import '../../data/repositories/session_repository.dart';

/// Modo (Remoto/Presencial) e papel (Cliente/Prestador) da sessão atual,
/// para exibir na `MyProfileScreen`.
///
/// `FutureProvider` (em vez de `StatefulWidget` + `initState`) para que
/// `MyProfileScreen` seja um `ConsumerWidget` simples — exatamente o
/// mesmo padrão de widget usado por `HomeScreen`, sem introduzir uma
/// combinação `StatefulWidget`+`Riverpod` que nenhuma outra aba usa.
final profileSessionProvider = FutureProvider<(AppMode?, UserRole?)>((ref) async {
  try {
    final mode = await SessionRepository.instance.getAppMode();
    final role = await SessionRepository.instance.getUserRole();
    return (mode, role);
  } catch (_) {
    // Nunca deixa uma leitura inesperada do SharedPreferences quebrar a
    // tela — na pior hipótese, Modo/Papel aparecem como "—".
    return (null, null);
  }
});
