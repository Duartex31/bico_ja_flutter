import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/enums.dart';
import '../../data/repositories/session_repository.dart';

/// Estado global do modo do app (Remoto/Presencial), usado pela
/// `HomeScreen` (toggle no header) e futuramente por outras telas
/// (Search, filtros, etc). Persiste a escolha via `SessionRepository`,
/// então o toggle sobrevive a reinícios do app.
class AppModeNotifier extends StateNotifier<AppMode> {
  AppModeNotifier() : super(AppMode.presencial) {
    _restore();
  }

  Future<void> _restore() async {
    final saved = await SessionRepository.instance.getAppMode();
    if (saved != null) state = saved;
  }

  Future<void> set(AppMode mode) async {
    if (state == mode) return;
    state = mode;
    await SessionRepository.instance.saveAppMode(mode);
  }

  Future<void> toggle() async {
    await set(state == AppMode.remoto ? AppMode.presencial : AppMode.remoto);
  }
}

final appModeProvider = StateNotifierProvider<AppModeNotifier, AppMode>((ref) => AppModeNotifier());
