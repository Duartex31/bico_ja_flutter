import 'package:shared_preferences/shared_preferences.dart';
import '../models/enums.dart';

/// Resultado da verificação de sessão feita na Splash Screen.
enum SessionDestination {
  /// Usuário nunca abriu o app → mostrar onboarding.
  onboarding,

  /// Já viu o onboarding mas não está logado → mostrar tela de login/cadastro.
  auth,

  /// Está logado mas ainda não escolheu Remoto/Presencial nesta sessão.
  modeSelect,

  /// Sessão válida e modo já escolhido → pular direto para dentro do app.
  home,
}

/// Repositório responsável por checar/persistir a sessão do usuário.
///
/// Fase 1: usa apenas `SharedPreferences` local (sem backend).
/// Fase 2: trocar `login`/`register` por chamadas reais de API (Firebase
/// Auth, JWT próprio, etc.), mantendo a mesma interface pública para não
/// impactar as telas que já consomem este repositório.
class SessionRepository {
  SessionRepository._();
  static final SessionRepository instance = SessionRepository._();

  static const _kHasSeenOnboarding = 'has_seen_onboarding';
  static const _kHasSeenTutorial = 'has_seen_tutorial';
  static const _kIsLoggedIn = 'is_logged_in';
  static const _kUserRole = 'user_role';
  static const _kUserName = 'user_name';
  static const _kAppMode = 'app_mode';

  /// Chamado pela Splash Screen. Decide para onde navegar em seguida.
  Future<SessionDestination> checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool(_kHasSeenOnboarding) ?? false;
    final isLoggedIn = prefs.getBool(_kIsLoggedIn) ?? false;
    final appMode = prefs.getString(_kAppMode);

    if (!hasSeenOnboarding) return SessionDestination.onboarding;
    if (!isLoggedIn) return SessionDestination.auth;
    if (appMode == null) return SessionDestination.modeSelect;
    return SessionDestination.home;
  }

  Future<void> markOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHasSeenOnboarding, true);
  }

  /// Tutorial geral do app (como pedir serviço, virar profissional e usar
  /// o Social) — mostrado apenas na primeira vez que o usuário entra no
  /// app. `hasSeenTutorial` controla isso.
  Future<bool> hasSeenTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kHasSeenTutorial) ?? false;
  }

  Future<void> markTutorialSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHasSeenTutorial, true);
  }

  /// Persiste a escolha Remoto/Presencial feita na `ModeSelectScreen`.
  Future<void> saveAppMode(AppMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAppMode, mode.name);
  }

  /// Retorna `null` (em vez de lançar exceção) se o valor salvo não
  /// corresponder a nenhum `AppMode` válido — ex.: dado antigo/corrompido
  /// de uma versão anterior do app. Sem essa proteção, `firstWhere` sem
  /// `orElse` lançava uma exceção não tratada aqui, o que quebrava a
  /// tela de Perfil (única tela que chama este método).
  Future<AppMode?> getAppMode() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_kAppMode);
    if (value == null) return null;
    for (final mode in AppMode.values) {
      if (mode.name == value) return mode;
    }
    return null;
  }

  /// Papel (Cliente/Prestador) escolhido no cadastro — usado para
  /// personalizar telas futuras (ex.: MyProfileScreen). Mesma proteção
  /// contra valor salvo inválido descrita em `getAppMode`.
  Future<UserRole?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_kUserRole);
    if (value == null) return null;
    for (final role in UserRole.values) {
      if (role.name == value) return role;
    }
    return null;
  }

  /// Nome de exibição do usuário atualmente logado (ou `null` se não
  /// houver sessão / nome salvo ainda). Usado pela saudação da Home via
  /// `currentUserProvider` — nunca deve haver um nome fixo no código.
  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUserName);
  }

  /// Atualiza o nome salvo — chamado pelo `currentUserProvider` sempre
  /// que o nome muda (login, cadastro e, futuramente, edição de perfil).
  Future<void> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserName, name);
  }

  /// Login mockado — Fase 1 apenas simula latência de rede e sempre
  /// autentica com sucesso. Fase 2: substituir pela chamada real de API,
  /// que devolveria o nome verdadeiro do usuário (o `displayName`
  /// derivado aqui deixa de ser necessário nesse ponto).
  ///
  /// Retorna o nome de exibição resolvido, para quem chamou atualizar a
  /// UI imediatamente (ex.: `currentUserProvider`).
  Future<String> login({required String identifier, required String password}) async {
    await Future.delayed(const Duration(milliseconds: 900));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIsLoggedIn, true);

    final displayName = _deriveNameFromIdentifier(identifier);
    await prefs.setString(_kUserName, displayName);
    return displayName;
  }

  /// Cadastro mockado — Fase 1 apenas simula latência de rede.
  /// Retorna o nome de exibição (o mesmo `name` informado no formulário).
  Future<String> register({
    required String name,
    required String email,
    required UserRole role,
  }) async {
    await Future.delayed(const Duration(milliseconds: 900));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIsLoggedIn, true);
    await prefs.setString(_kUserName, name);
    await prefs.setString(_kUserRole, role.name);
    return name;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIsLoggedIn, false);
    await prefs.remove(_kAppMode);
    await prefs.remove(_kUserName);
    await prefs.remove(_kUserRole);
  }

  /// Deriva um nome de exibição a partir do identificador de login
  /// (e-mail ou telefone), já que o mock não tem uma base de usuários
  /// para consultar. Ex.: "lucas.andrade@email.com" → "Lucas".
  /// Fase 2 (API real): esta função deixa de ser usada — o nome viria
  /// pronto da resposta de autenticação.
  String _deriveNameFromIdentifier(String identifier) {
    final local = identifier.split('@').first.trim();
    if (local.isEmpty) return 'Usuário';
    final firstPart = local.split(RegExp(r'[._\-\s0-9]+')).firstWhere((s) => s.isNotEmpty, orElse: () => local);
    return firstPart[0].toUpperCase() + firstPart.substring(1).toLowerCase();
  }
}
