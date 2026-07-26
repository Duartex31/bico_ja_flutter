import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/chat_item.dart';
import '../../data/models/enums.dart';
import '../../data/models/provider.dart' as models;
import '../../data/models/service_category.dart';
import '../../data/models/service_order.dart';
import '../../data/repositories/repositories.dart';
import '../../features/auth/screens/auth_screen.dart';
import '../../features/chat/screens/chat_detail_screen.dart';
import '../../features/chat/screens/chats_screen.dart';
import '../../features/emergencies/screens/emergencies_screen.dart';
import '../../features/errors/screens/no_internet_screen.dart';
import '../../features/errors/screens/not_found_screen.dart';
import '../../features/history/screens/history_screen.dart';
import '../../features/home/screens/agenda_screen.dart';
import '../../features/home/screens/all_categories_screen.dart';
import '../../features/home/screens/category_results_screen.dart';
import '../../features/home/screens/home_provider_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/map/screens/change_location_screen.dart';
import '../../features/map/screens/map_screen.dart';
import '../../features/mode_select/screens/mode_select_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/ongoing_services/screens/ongoing_services_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/profile/screens/my_profile_screen.dart';
import '../../features/provider_detail/screens/provider_detail_screen.dart';
import '../../features/guarantee/screens/guarantee_screen.dart';
import '../../features/ranking/screens/ranking_screen.dart';
import '../../features/tutorial/screens/tutorial_gate.dart';
import '../../features/reviews/screens/my_reviews_screen.dart';
import '../../features/reviews/screens/rate_service_screen.dart';
import '../../features/search/screens/search_screen.dart';
import '../../features/service_request/screens/my_requests_screen.dart';
import '../../features/service_request/screens/service_request_screen.dart';
import '../../features/settings/screens/privacy_policy_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/settings/screens/terms_of_use_screen.dart';
import '../../features/social/screens/opportunity_detail_screen.dart';
import '../../features/social/screens/post_opportunity_screen.dart';
import '../../features/social/screens/send_proposal_screen.dart';
import '../../features/social/screens/social_feed_screen.dart';
import '../../features/splash/screens/splash_screen.dart';
import '../../features/wallet/screens/provider_blocked_screen.dart';
import '../../features/wallet/screens/wallet_screen.dart';
import '../providers/user_mode_provider.dart';
import 'app_routes.dart';
import 'scaffold_with_nav_bar.dart';

/// Router do app. Cobre o fluxo inicial completo:
/// Splash → Onboarding → Auth → ModeSelect → **Home (com bottom nav)**,
/// e o fluxo principal de contratação:
/// Buscar/Home → **ProviderDetail** → **ServiceRequest**.
///
/// As 5 abas principais (Home/Buscar/Conversas/Carteira/Perfil) vivem
/// dentro de um `StatefulShellRoute.indexedStack`, que mantém o estado de
/// cada aba ao trocar entre elas. `ProviderDetailScreen` e
/// `ServiceRequestScreen` ficam **fora** do shell — são empilhadas por
/// cima com `context.push`, ocupando a tela cheia sem bottom nav, igual
/// ao comportamento do protótipo original.
final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => SplashScreen(
        onFinished: (destination) {
          switch (destination) {
            case SessionDestination.onboarding:
              context.go(AppRoutes.onboarding);
            case SessionDestination.auth:
              context.go(AppRoutes.auth);
            case SessionDestination.modeSelect:
              context.go(AppRoutes.modeSelect);
            case SessionDestination.home:
              context.go(AppRoutes.home);
          }
        },
      ),
    ),
    GoRoute(
      path: AppRoutes.onboarding,
      builder: (context, state) => OnboardingScreen(
        // Botão "Começar!" (ou "Pular") → sempre segue para a Autenticação.
        onDone: () => context.go(AppRoutes.auth),
      ),
    ),
    GoRoute(
      path: AppRoutes.auth,
      builder: (context, state) => AuthScreen(
        // Login OU Cadastro concluído com sucesso → escolher modo do app.
        onDone: () => context.go(AppRoutes.modeSelect),
      ),
    ),
    GoRoute(
      path: AppRoutes.modeSelect,
      builder: (context, state) => ModeSelectScreen(
        onSelect: (mode) => context.go(AppRoutes.home),
      ),
    ),

    // ── As 5 abas principais, com bottom nav persistente ──
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => ScaffoldWithNavBar(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => TutorialGate(
                child: Consumer(
                  builder: (context, ref, _) {
                    final userMode = ref.watch(userModeProvider);
                    if (userMode == UserMode.prestador) {
                      return HomeProviderScreen(
                        onGoToRequests: () => _goToBranch(context, 1),
                        onGoToWallet: () => _goToBranch(context, 3),
                        onOpenAgenda: () => context.push(AppRoutes.agenda),
                        onOpenSocial: () => context.push(AppRoutes.social),
                      );
                    }
                    return HomeScreen(
                      // Botão de busca / categorias na Home → troca para a aba Buscar.
                      onGoToSearch: () => _goToBranch(context, 1),
                      onOpenProvider: (provider) => _openProviderDetail(context, provider),
                      onOpenNotifications: () => context.push(AppRoutes.notifications),
                      onOpenEmergencies: () => context.push(AppRoutes.emergencies),
                      onOpenOngoingServices: () => context.push(AppRoutes.ongoingServices),
                      onOpenAllCategories: () => context.push(AppRoutes.allCategories),
                      onOpenCategory: (category) => _openCategoryResults(context, category),
                      // Contratação Rápida foi removida (Sprint V4.1 — item
                      // 1): substituída pelo módulo Social.
                      onOpenSocial: () => context.push(AppRoutes.social),
                      onOpenMap: () => context.push(AppRoutes.map),
                      onChangeLocation: () => context.push(AppRoutes.changeLocation),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.search,
              // Cliente: Buscar profissionais. Prestador: Novas
              // Solicitações — mesmo slot da barra, conteúdo por modo
              // (reorganização de arquitetura desta sprint).
              builder: (context, state) => Consumer(
                builder: (context, ref, _) {
                  final userMode = ref.watch(userModeProvider);
                  if (userMode == UserMode.prestador) return const MyRequestsScreen();
                  return SearchScreen(onOpenProvider: (provider) => _openProviderDetail(context, provider));
                },
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.chats,
              builder: (context, state) => ChatsScreen(
                onOpenChat: (chat) => _openChatDetail(context, chat),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.wallet,
              // Cliente: Serviços (acompanhamento, sem dados financeiros
              // — Carteira é exclusiva do Prestador). Prestador: Carteira.
              builder: (context, state) => Consumer(
                builder: (context, ref, _) {
                  final userMode = ref.watch(userModeProvider);
                  if (userMode == UserMode.prestador) return const WalletScreen();
                  return OngoingServicesScreen(
                    onOpenChat: (chat) => _openChatDetail(context, chat),
                    onGoToChats: () => _goToBranch(context, 2),
                  );
                },
              ),
            ),
          ],
        ),
        StatefulShellBranch(routes: [GoRoute(path: AppRoutes.profile, builder: (context, state) => const MyProfileScreen())]),
      ],
    ),

    // ── Telas empilhadas (tela cheia, sem bottom nav) ──
    GoRoute(
      path: AppRoutes.providerDetail,
      builder: (context, state) => ProviderDetailScreen(
        provider: state.extra as models.Provider,
        onHire: () => _openServiceRequest(context, state.extra as models.Provider),
        onOpenMap: () => context.push(AppRoutes.map),
      ),
    ),
    GoRoute(
      path: AppRoutes.serviceRequest,
      builder: (context, state) => ServiceRequestScreen(
        provider: state.extra as models.Provider,
        // "Acompanhar no Chat" → abre a conversa com este prestador,
        // se já existir (Módulo 1); senão, cai na aba Conversas.
        onTrackInChat: () {
          final provider = state.extra as models.Provider;
          final chat = ChatRepository.instance.findByProviderId(provider.id);
          if (chat != null) {
            context.go(AppRoutes.chats);
            _openChatDetail(context, chat);
          } else {
            context.go(AppRoutes.chats);
          }
        },
      ),
    ),

    // ── Novas telas da V2 (Fases 1, 5, 6 e 9) — mesmo padrão de tela
    // cheia empilhada, sem bottom nav. ──
    GoRoute(path: AppRoutes.editProfile, builder: (context, state) => const EditProfileScreen()),
    GoRoute(path: AppRoutes.history, builder: (context, state) => const HistoryScreen()),
    GoRoute(path: AppRoutes.myReviews, builder: (context, state) => const MyReviewsScreen()),
    GoRoute(path: AppRoutes.ranking, builder: (context, state) => const RankingScreen()),
    GoRoute(path: AppRoutes.guarantee, builder: (context, state) => const GuaranteeScreen()),
    GoRoute(
      path: AppRoutes.rateService,
      builder: (context, state) => RateServiceScreen(
        order: state.extra as ServiceOrder,
        onSubmitted: () {},
      ),
    ),
    GoRoute(path: AppRoutes.settings, builder: (context, state) => const SettingsScreen()),
    GoRoute(path: AppRoutes.notifications, builder: (context, state) => const NotificationsScreen()),
    GoRoute(path: AppRoutes.myRequests, builder: (context, state) => const MyRequestsScreen()),

    // ── Sprint V2 — Módulos 1 a 4 ──
    GoRoute(
      path: AppRoutes.chatDetail,
      builder: (context, state) => ChatDetailScreen(chat: state.extra as ChatItem),
    ),
    GoRoute(path: AppRoutes.emergencies, builder: (context, state) => const EmergenciesScreen()),
    GoRoute(
      path: AppRoutes.ongoingServices,
      builder: (context, state) => OngoingServicesScreen(
        onOpenChat: (chat) => _openChatDetail(context, chat),
        onGoToChats: () => context.go(AppRoutes.chats),
      ),
    ),

    // ── Carteira/Termos/Erros (Sacar, Pagar Prestador, bloqueio,
    // Termo de Uso, telas de erro) ──
    GoRoute(path: AppRoutes.providerBlocked, builder: (context, state) => const ProviderBlockedScreen()),
    GoRoute(path: AppRoutes.termsOfUse, builder: (context, state) => const TermsOfUseScreen()),
    GoRoute(path: AppRoutes.privacyPolicy, builder: (context, state) => const PrivacyPolicyScreen()),
    GoRoute(path: AppRoutes.noInternet, builder: (context, state) => const NoInternetScreen()),
    GoRoute(path: AppRoutes.notFound, builder: (context, state) => const NotFoundScreen()),
    GoRoute(path: AppRoutes.agenda, builder: (context, state) => const AgendaScreen()),
    GoRoute(
      path: AppRoutes.allCategories,
      builder: (context, state) => AllCategoriesScreen(
        onOpenCategory: (category) => _openCategoryResults(context, category),
      ),
    ),
    GoRoute(
      path: AppRoutes.categoryResults,
      builder: (context, state) => CategoryResultsScreen(
        category: state.extra as ServiceCategory,
        onOpenProvider: (provider) => _openProviderDetail(context, provider),
      ),
    ),

    // ── Módulo Social (Sprint V4) ──
    GoRoute(
      path: AppRoutes.social,
      builder: (context, state) => SocialFeedScreen(
        onOpenOpportunity: (opportunity) => _openOpportunityDetail(context, opportunity.id),
        onPostOpportunity: () => context.push(AppRoutes.postOpportunity),
      ),
    ),
    GoRoute(
      path: AppRoutes.postOpportunity,
      builder: (context, state) => PostOpportunityScreen(
        onPublished: (opportunity) {
          // Publicado → volta para o feed, que já reflete a nova
          // oportunidade (mesmo `SocialRepository`, sem recarregar nada).
          context.pop();
        },
      ),
    ),
    GoRoute(
      path: AppRoutes.opportunityDetail,
      builder: (context, state) => OpportunityDetailScreen(
        opportunityId: state.extra as int,
        onSendProposal: () => _openSendProposal(context, state.extra as int),
      ),
    ),
    GoRoute(
      path: AppRoutes.sendProposal,
      builder: (context, state) => SendProposalScreen(
        opportunityId: state.extra as int,
        onSent: () {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('Proposta enviada com sucesso!')));
          context.pop();
        },
      ),
    ),

    // ── Módulo de Localização (Sprint V3) ──
    GoRoute(
      path: AppRoutes.map,
      builder: (context, state) => MapScreen(
        onOpenProvider: (provider) => _openProviderDetail(context, provider),
      ),
    ),
    GoRoute(path: AppRoutes.changeLocation, builder: (context, state) => const ChangeLocationScreen()),
  ],
  // Qualquer rota desconhecida, ou navegação com dado inválido (ex.:
  // `state.extra` nulo num `as Provider`/`as ChatItem`), cai na tela
  // "Serviço não encontrado" em vez da tela de erro genérica do
  // Flutter — pedido explícito desta sprint.
  errorBuilder: (context, state) => const NotFoundScreen(),
);

/// Troca de aba a partir de uma tela que está dentro do shell (ex.: botão
/// de busca na Home) usando o `StatefulNavigationShell` mais próximo,
/// preservando o comportamento de `goBranch` (em vez de um `context.go`
/// solto, que recriaria a branch do zero).
void _goToBranch(BuildContext context, int index) {
  final shell = StatefulNavigationShell.maybeOf(context);
  if (shell != null) {
    shell.goBranch(index);
  } else {
    context.go(AppRoutes.search);
  }
}

/// Abre o perfil completo de um prestador, empilhado por cima da bottom
/// nav. O objeto `Provider` inteiro viaja via `extra` (dado mockado, sem
/// necessidade de um `id` na URL nesta fase).
void _openProviderDetail(BuildContext context, models.Provider provider) {
  context.push(AppRoutes.providerDetail, extra: provider);
}

void _openServiceRequest(BuildContext context, models.Provider provider) {
  context.push(AppRoutes.serviceRequest, extra: provider);
}

/// Abre a conversa com um prestador (Módulo 1 — Chat completo).
void _openChatDetail(BuildContext context, ChatItem chat) {
  context.push(AppRoutes.chatDetail, extra: chat);
}

/// Abre a tela exclusiva de uma categoria (Home → categoria).
void _openCategoryResults(BuildContext context, ServiceCategory category) {
  context.push(AppRoutes.categoryResults, extra: category);
}

/// Abre o detalhe de uma oportunidade do Social (Sprint V4).
void _openOpportunityDetail(BuildContext context, int opportunityId) {
  context.push(AppRoutes.opportunityDetail, extra: opportunityId);
}

/// Abre o envio de proposta para uma oportunidade do Social.
void _openSendProposal(BuildContext context, int opportunityId) {
  context.push(AppRoutes.sendProposal, extra: opportunityId);
}
