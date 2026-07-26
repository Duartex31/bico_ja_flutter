import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

/// Repositório do perfil completo do usuário (Fase 1 da V2).
///
/// Persiste como JSON em `SharedPreferences` — mesma estratégia usada
/// por `SessionRepository` no restante do app (sem backend ainda).
/// Fase futura (API real): troca só o corpo dos métodos.
class UserProfileRepository {
  UserProfileRepository._();
  static final UserProfileRepository instance = UserProfileRepository._();

  static const _kProfile = 'user_profile_json';

  Future<UserProfile> getProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kProfile);
    if (raw == null) return UserProfile.empty;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // Dado corrompido/antigo — nunca quebra a tela, volta ao vazio.
      return UserProfile.empty;
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProfile, jsonEncode(profile.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kProfile);
  }
}
