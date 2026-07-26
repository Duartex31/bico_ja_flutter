import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/user_profile_repository.dart';

/// Estado global do perfil completo do usuário (Fase 1 da V2).
///
/// Mesmo padrão de `currentUserProvider`/`appModeProvider`: carrega do
/// repositório na criação, e qualquer tela que salvar uma alteração
/// (hoje só `EditProfileScreen`) chama `save()` — todas as telas que
/// exibem dados do perfil (`MyProfileScreen`) atualizam sozinhas.
class UserProfileNotifier extends StateNotifier<UserProfile> {
  UserProfileNotifier() : super(UserProfile.empty) {
    _restore();
  }

  Future<void> _restore() async {
    state = await UserProfileRepository.instance.getProfile();
  }

  Future<void> save(UserProfile profile) async {
    state = profile;
    await UserProfileRepository.instance.saveProfile(profile);
  }

  Future<void> clear() async {
    state = UserProfile.empty;
    await UserProfileRepository.instance.clear();
  }
}

final userProfileProvider = StateNotifierProvider<UserProfileNotifier, UserProfile>(
  (ref) => UserProfileNotifier(),
);
