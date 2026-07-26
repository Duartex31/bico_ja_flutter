import 'package:flutter/material.dart';

/// Paleta de cores do Bico Já — extraída 1:1 de `src/styles/theme.css`
/// e dos valores inline usados em `App.tsx` (categorias, status, emergências).
///
/// Mantemos os mesmos hex do design original para garantir fidelidade visual.
abstract class AppColors {
  // ── Tokens base (theme.css :root) ──────────────────────────
  static const background = Color(0xFFF8FAFF);
  static const foreground = Color(0xFF0F172A);
  static const card = Color(0xFFFFFFFF);
  static const cardForeground = Color(0xFF0F172A);

  static const primary = Color(0xFF1652F0); // azul Bico Já
  static const primaryForeground = Color(0xFFFFFFFF);

  static const secondary = Color(0xFF00C851); // verde
  static const secondaryForeground = Color(0xFFFFFFFF);

  static const muted = Color(0xFFF1F5F9);
  static const mutedForeground = Color(0xFF64748B);

  static const accent = Color(0xFFEEF2FF);
  static const accentForeground = Color(0xFF1652F0);

  static const destructive = Color(0xFFEF4444);
  static const destructiveForeground = Color(0xFFFFFFFF);

  static const border = Color(0x140F172A); // rgba(15,23,42,0.08)
  static const inputBackground = Color(0xFFF1F5F9);
  static const switchBackground = Color(0xFFCBD5E1);
  static const ring = Color(0xFF1652F0);

  // Cores de gráfico / destaque (chart-1..5)
  static const chart1 = Color(0xFF1652F0);
  static const chart2 = Color(0xFF00C851);
  static const chart3 = Color(0xFFF59E0B);
  static const chart4 = Color(0xFF8B5CF6);
  static const chart5 = Color(0xFFEF4444);

  static const radius = 16.0; // 1rem

  // ── Status do prestador (STATUS_CFG em App.tsx) ────────────
  // dot = cor do pontinho | bg/text = cor da pílula (StatusBadge)
  static const statusOnlineDot = Color(0xFF22C55E);
  static const statusOnlineBg = Color(0xFFDCFCE7);
  static const statusOnlineText = Color(0xFF15803D);

  static const statusAusenteDot = Color(0xFFEAB308);
  static const statusAusenteBg = Color(0xFFFEF9C3);
  static const statusAusenteText = Color(0xFFA16207);

  static const statusOfflineDot = Color(0xFFEF4444);
  static const statusOfflineBg = Color(0xFFFEE2E2);
  static const statusOfflineText = Color(0xFFB91C1C);

  // ── Modalidade do serviço (ModeBadge em App.tsx) ───────────
  static const modePresencialBg = Color(0xFFFFF7ED);
  static const modePresencialFg = Color(0xFFEA580C);
  static const modePresencialBorder = Color(0xFFFDBA74);

  static const modeRemotoBg = Color(0xFFEFF6FF);
  static const modeRemotoFg = Color(0xFF1D4ED8);
  static const modeRemotoBorder = Color(0xFF93C5FD);

  static const modeAmbosBg = Color(0xFFF5F3FF);
  static const modeAmbosFg = Color(0xFF6D28D9);
  static const modeAmbosBorder = Color(0xFFC4B5FD);

  // ── Status do pedido de serviço (SVC_STATUS_CFG em App.tsx) ─
  static const svcContratadoBg = Color(0xFFEEF2FF);
  static const svcContratadoText = Color(0xFF1D4ED8);
  static const svcContratadoDot = Color(0xFF3B82F6);

  static const svcEmAndamentoBg = Color(0xFFFFF7ED);
  static const svcEmAndamentoText = Color(0xFFC2410C);
  static const svcEmAndamentoDot = Color(0xFFF97316);

  static const svcConcluidoBg = Color(0xFFDCFCE7);
  static const svcConcluidoText = Color(0xFF15803D);
  static const svcConcluidoDot = Color(0xFF22C55E);

  static const svcCanceladoBg = Color(0xFFF3F4F6);
  static const svcCanceladoText = Color(0xFF6B7280);
  static const svcCanceladoDot = Color(0xFF9CA3AF);

  // ── HomeScreen: gradientes por modo (isRemoto ? ... : ...) ──
  static const homeHeaderRemoto = [Color(0xFF0A1628), Color(0xFF1652F0)];
  static const homeHeaderPresencial = [Color(0xFF052E1A), Color(0xFF00924A)];
  static const homeAccentRemoto = Color(0xFF1652F0);
  static const homeAccentPresencial = Color(0xFF00924A);

  // Banners da Home.
  static const emergencyBannerGradient = [Color(0xFF991B1B), Color(0xFFC2410C)];
  static const activeServicesBg = Color(0xFFFFF7ED);
  static const activeServicesBorder = Color(0xFFFED7AA);
  static const activeServicesText = Color(0xFF7C2D12); // orange-900
  static const activeServicesSubtext = Color(0xB37C4A03); // orange-700/70
  static const liveMapGradient = [Color(0xFF1B1D2E), Color(0xFF2C2E4A)];
  static const liveMapBorder = Color(0xFF363854);
  static const promoOverlayStart = Color(0xEB1652F0); // rgba(22,82,240,0.92)

  // ── Status bar por tela (sbConfig em App.tsx) ──────────────
  static const sbSplash = Color(0xFF1652F0);
  static const sbOnboarding = Color(0xFFFFFFFF);
  static const sbModeSelect = Color(0xFF06090F);
  static const sbHomeRemoto = Color(0xFF0A1628);
  static const sbHomePresencial = Color(0xFF052E1A);
  static const sbWallet = Color(0xFFF8FAFF);
  static const sbNearbyMap = Color(0xFF1B1D2E);
  static const sbEmergencies = Color(0xFF7F1D1D);
  static const sbMatching = Color(0xFF070A12);

  // ── Categorias de serviço (CATS) ───────────────────────────
  static const catLimpezaBg = Color(0xFFE0F2FE);
  static const catLimpezaFg = Color(0xFF0284C7);
  static const catJardinagemBg = Color(0xFFDCFCE7);
  static const catJardinagemFg = Color(0xFF16A34A);
  static const catEletricoBg = Color(0xFFFEF9C3);
  static const catEletricoFg = Color(0xFFCA8A04);
  static const catEncanadorBg = Color(0xFFFEE2E2);
  static const catEncanadorFg = Color(0xFFDC2626);
  static const catPinturaBg = Color(0xFFF3E8FF);
  static const catPinturaFg = Color(0xFF9333EA);
  static const catFretesBg = Color(0xFFFFE4E6);
  static const catFretesFg = Color(0xFFE11D48);
  static const catAulasBg = Color(0xFFDBEAFE);
  static const catAulasFg = Color(0xFF1D4ED8);
  static const catFotoBg = Color(0xFFFFF7ED);
  static const catFotoFg = Color(0xFFEA580C);
  static const catTechBg = Color(0xFFF0FDF4);
  static const catTechFg = Color(0xFF15803D);
  static const catCuidadorBg = Color(0xFFFCE7F3);
  static const catCuidadorFg = Color(0xFFDB2777);
  static const catPetBg = Color(0xFFFEF3C7);
  static const catPetFg = Color(0xFFD97706);
  static const catReformasBg = Color(0xFFF1F5F9);
  static const catReformasFg = Color(0xFF475569);

  // ── Emergências (EMG_CATS) ─────────────────────────────────
  static const emgTodos = Color(0xFFEF4444);
  static const emgEletrico = Color(0xFFF59E0B);
  static const emgEncanador = Color(0xFF3B82F6);
  static const emgChaveiro = Color(0xFF10B981);
  static const emgGuincho = Color(0xFF8B5CF6);
  static const emgVidraceiro = Color(0xFFEC4899);

  // ── Estrelas de avaliação ───────────────────────────────────
  static const starFilled = Color(0xFFFBBF24); // amber-400
  static const starEmpty = Color(0xFFE5E7EB); // gray-200

  // ── Tema escuro — só as superfícies mudam (fundo/cartão/texto/
  // borda); `primary` (#1652F0) e `secondary` (#00C851) permanecem
  // exatamente os mesmos, para preservar a identidade visual da marca
  // em ambos os temas. ──
  static const darkBackground = Color(0xFF0B0F19);
  static const darkCard = Color(0xFF151A26);
  static const darkForeground = Color(0xFFF1F5F9);
  static const darkMutedForeground = Color(0xFF94A3B8);
  static const darkBorder = Color(0xFF262E3F);
  static const darkInputBackground = Color(0xFF1E2532);
}
