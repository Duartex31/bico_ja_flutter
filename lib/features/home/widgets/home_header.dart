import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/enums.dart';

/// Cabeçalho com gradiente da Home — porta fiel do topo de `HomeScreen`
/// em App.tsx: saudação + sino de notificações, toggle Presencial/Remoto,
/// barra de busca (botão) e CTA de Contratação Rápida.
class HomeHeader extends StatelessWidget {
  final AppMode appMode;
  final VoidCallback onToggleMode;
  final VoidCallback onSearchTap;

  /// Abre a central de notificações (Fase 8 da V2). Opcional para não
  /// quebrar nenhum outro uso existente de `HomeHeader`.
  final VoidCallback? onNotificationsTap;

  /// Nome de exibição do usuário logado (já resolvido para o primeiro
  /// nome por quem chama). `null` enquanto a sessão ainda está
  /// carregando — nunca um nome fixo.
  final String? userName;
  final int notificationCount;

  /// Localização atual, já formatada (ex.: "Pinheiros, São Paulo") —
  /// `null` enquanto ainda está carregando. `onLocationTap` abre a
  /// tela de alteração manual (`ChangeLocationScreen`). Ambos
  /// opcionais para não quebrar nenhum outro uso existente de
  /// `HomeHeader` (Sprint V3 — Módulo de Localização).
  final String? locationLabel;
  final VoidCallback? onLocationTap;

  const HomeHeader({
    super.key,
    required this.appMode,
    required this.onToggleMode,
    required this.onSearchTap,
    required this.userName,
    this.onNotificationsTap,
    this.notificationCount = 3,
    this.locationLabel,
    this.onLocationTap,
  });

  bool get _isRemoto => appMode == AppMode.remoto;

  @override
  Widget build(BuildContext context) {
    final accentColor = _isRemoto ? AppColors.homeAccentRemoto : AppColors.homeAccentPresencial;
    final gradientColors = _isRemoto ? AppColors.homeHeaderRemoto : AppColors.homeHeaderPresencial;
    final greeting = userName == null || userName!.isEmpty ? 'Olá!' : 'Olá, $userName!';

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(-0.6, -1),
          end: const Alignment(0.6, 1),
          colors: gradientColors,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Saudação + sino.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: onNotificationsTap,
                child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(LucideIcons.bell, size: 18, color: Colors.white),
                  ),
                  if (notificationCount > 0)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        width: 16,
                        height: 16,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(color: Color(0xFFEF4444), shape: BoxShape.circle),
                        child: Text(
                          '$notificationCount',
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                ],
                ),
              ),
            ],
          ),

          // Localização atual (Sprint V3 — Módulo de Localização).
          if (onLocationTap != null) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: onLocationTap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.mapPin, size: 13, color: Colors.white),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      locationLabel ?? 'Detectando localização...',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withValues(alpha: 0.85), fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(LucideIcons.chevronDown, size: 12, color: Colors.white.withValues(alpha: 0.75)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),

          // Toggle Presencial / Remoto.
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _ModeToggleButton(
                    emoji: '📍',
                    label: 'Presencial',
                    active: !_isRemoto,
                    activeColor: AppColors.homeAccentPresencial,
                    onTap: _isRemoto ? onToggleMode : null,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _ModeToggleButton(
                    emoji: '⚡',
                    label: 'Remoto',
                    active: _isRemoto,
                    activeColor: AppColors.homeAccentRemoto,
                    onTap: _isRemoto ? null : onToggleMode,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Barra de busca (botão → aba Buscar).
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onSearchTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    const Icon(LucideIcons.search, size: 17, color: Color(0xFF9CA3AF)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'O que você precisa hoje?',
                        style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF9CA3AF)),
                      ),
                    ),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(color: accentColor, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(LucideIcons.slidersHorizontal, size: 14, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeToggleButton extends StatelessWidget {
  final String emoji;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback? onTap;

  const _ModeToggleButton({
    required this.emoji,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: active ? [const BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 2))] : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.bodySmallMedium.copyWith(
                fontWeight: FontWeight.w900,
                color: active ? activeColor : Colors.white.withValues(alpha: 0.55),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
