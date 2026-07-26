import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_mode_provider.dart';
import '../../../core/providers/current_user_provider.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/name_utils.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/provider.dart' as models;
import '../../../data/models/service_category.dart';
import '../../../data/mock/mock_categories.dart';
import '../../../data/repositories/repositories.dart';
import '../widgets/active_services_banner.dart';
import '../widgets/category_grid.dart';
import '../widgets/emergency_banner.dart';
import '../widgets/home_header.dart';
import '../widgets/live_map_banner.dart';
import '../widgets/nearby_provider_card.dart';
import '../widgets/social_entry_banner.dart';
import '../../wallet/screens/provider_blocked_screen.dart';

/// Home do Cliente — porta fiel de `HomeScreen` em App.tsx.
///
/// Composta por widgets menores (`HomeHeader`, `EmergencyBanner`,
/// `CategoryGrid`, `SocialEntryBanner`, `ActiveServicesBanner`, `LiveMapBanner`,
/// `NearbyProviderCard`) para manter cada arquivo pequeno e testável —
/// ver `lib/features/home/widgets/`.
///
/// Todos os dados (prestadores, serviços, emergências) vêm dos
/// repositórios em `data/repositories/` — nenhuma tela acessa os mocks
/// diretamente, o que evita duplicação de lógica de filtro e centraliza
/// a troca futura por uma API real num único lugar.
///
/// O modo Remoto/Presencial vem do `appModeProvider` (Riverpod), que foi
/// inicializado na `ModeSelectScreen` e persiste entre sessões. A
/// saudação usa `currentUserProvider` — reativo, então atualiza sozinha
/// se outro usuário logar ou o nome for alterado no futuro.
class HomeScreen extends ConsumerWidget {
  /// Filtro de distância (km) usado no texto do banner de mapa.
  /// Fase 3 (GPS real): substituir por valor configurável pelo usuário.
  static const double _locationFilterKm = 5;

  final VoidCallback onGoToSearch;
  final void Function(models.Provider provider) onOpenProvider;

  /// Abre a central de notificações (Fase 8 da V2) — mesmo padrão de
  /// callback injetado pelo router usado em `onOpenProvider`.
  final VoidCallback onOpenNotifications;

  /// Módulos: Emergências (Módulo 3) e Serviços em Andamento (Módulo 4)
  /// — mesmo padrão de callback injetado pelo router. (Contratação
  /// Rápida foi removida na Sprint V4.1 — item 1: substituída pelo
  /// módulo Social.)
  final VoidCallback onOpenEmergencies;
  final VoidCallback onOpenOngoingServices;

  /// Tela "Todas as Categorias" e a tela exclusiva de uma categoria
  /// (ajuste desta sprint — antes, tocar numa categoria só ia para a
  /// aba Buscar).
  final VoidCallback onOpenAllCategories;
  final void Function(ServiceCategory category) onOpenCategory;

  /// Abre o módulo Social (Sprint V4) — Presencial ou Digital conforme
  /// o modo atual, decidido no router.
  final VoidCallback onOpenSocial;

  /// Abre o mapa completo de profissionais e a tela de alteração
  /// manual de localização (Sprint V3 — Módulo de Localização).
  final VoidCallback onOpenMap;
  final VoidCallback onChangeLocation;

  const HomeScreen({
    super.key,
    required this.onGoToSearch,
    required this.onOpenProvider,
    required this.onOpenNotifications,
    required this.onOpenEmergencies,
    required this.onOpenOngoingServices,
    required this.onOpenAllCategories,
    required this.onOpenCategory,
    required this.onOpenSocial,
    required this.onOpenMap,
    required this.onChangeLocation,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Item 9: bloqueio de conta é EXCLUSIVO do Cliente (taxa da
    // plataforma pendente). Quando bloqueado, a Home do cliente dá
    // lugar à tela "Conta Bloqueada".
    if (ClientBlockStatus.isBlocked) {
      return const ProviderBlockedScreen();
    }

    final appMode = ref.watch(appModeProvider);
    final location = ref.watch(locationProvider);
    final isRemoto = appMode == AppMode.remoto;
    final userFirstName = firstNameOf(ref.watch(currentUserProvider));

    final providerRepo = ProviderRepository.instance;
    final serviceRepo = ServiceOrderRepository.instance;
    final emergencyRepo = EmergencyRepository.instance;
    final notificationCount = NotificationRepository.instance.unreadCount;

    final filteredProviders = providerRepo.getByAppMode(appMode);

    final inProgress = serviceRepo.countByStatus(ServiceOrderStatus.emAndamento);
    final scheduled = serviceRepo.countByStatus(ServiceOrderStatus.contratado);
    final hasActiveServices = inProgress > 0 || scheduled > 0;

    final onlineEmergencyCount = emergencyRepo.onlineCount;
    final nearbyWithinRadius = providerRepo.countNearby(radiusKm: _locationFilterKm);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            HomeHeader(
              appMode: appMode,
              userName: userFirstName,
              notificationCount: notificationCount,
              onToggleMode: () => ref.read(appModeProvider.notifier).toggle(),
              onSearchTap: onGoToSearch,
              onNotificationsTap: onOpenNotifications,
              locationLabel: location.displayAddress,
              onLocationTap: onChangeLocation,
            ),
            EmergencyBanner(
              onlineCount: onlineEmergencyCount,
              onTap: onOpenEmergencies,
            ),
            const SizedBox(height: 8),
            CategoryGrid(
              categories: mockCategories,
              onTap: onOpenCategory,
              onSeeAll: onOpenAllCategories,
            ),
            const SizedBox(height: 24),
            SocialEntryBanner(appMode: appMode, onTap: onOpenSocial),
            if (hasActiveServices) ...[
              const SizedBox(height: 24),
              ActiveServicesBanner(
                inProgressCount: inProgress,
                scheduledCount: scheduled,
                onTap: onOpenOngoingServices,
              ),
            ],
            if (!isRemoto) ...[
              const SizedBox(height: 24),
              LiveMapBanner(
                nearbyCount: nearbyWithinRadius,
                radiusKm: _locationFilterKm,
                onTap: onOpenMap,
              ),
            ],
            const SizedBox(height: 24),
            _NearbyProvidersSection(
              isRemoto: isRemoto,
              providers: filteredProviders.take(4).toList(),
              onSeeAll: () => isRemoto ? onGoToSearch() : onOpenMap(),
              onOpenProvider: onOpenProvider,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _NearbyProvidersSection extends StatelessWidget {
  final bool isRemoto;
  final List<models.Provider> providers;
  final VoidCallback onSeeAll;
  final void Function(models.Provider provider) onOpenProvider;

  const _NearbyProvidersSection({
    required this.isRemoto,
    required this.providers,
    required this.onSeeAll,
    required this.onOpenProvider,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Perto de Você', style: Theme.of(context).textTheme.titleLarge),
              TextButton(
                onPressed: onSeeAll,
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 0)),
                child: Text(isRemoto ? 'Ver todos' : 'Ver no mapa'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            children: [
              for (final p in providers) ...[
                NearbyProviderCard(provider: p, onTap: () => onOpenProvider(p)),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
