import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../models/service_category.dart';
import 'mock_social_categories.dart';

/// Categorias de serviço exibidas na Home.
/// Porta fiel de `const CATS` em App.tsx (mesmos ícones lucide, mesmas cores).
final List<ServiceCategory> mockCategories = [
  const ServiceCategory(
    id: 1,
    label: 'Limpeza',
    icon: LucideIcons.droplets,
    background: AppColors.catLimpezaBg,
    foreground: AppColors.catLimpezaFg,
  ),
  const ServiceCategory(
    id: 2,
    label: 'Jardinagem',
    icon: LucideIcons.leaf,
    background: AppColors.catJardinagemBg,
    foreground: AppColors.catJardinagemFg,
  ),
  const ServiceCategory(
    id: 3,
    label: 'Elétrico',
    icon: LucideIcons.zap,
    background: AppColors.catEletricoBg,
    foreground: AppColors.catEletricoFg,
  ),
  const ServiceCategory(
    id: 4,
    label: 'Encanador',
    icon: LucideIcons.wrench,
    background: AppColors.catEncanadorBg,
    foreground: AppColors.catEncanadorFg,
  ),
  const ServiceCategory(
    id: 5,
    label: 'Pintura',
    icon: LucideIcons.paintbrush,
    background: AppColors.catPinturaBg,
    foreground: AppColors.catPinturaFg,
  ),
  const ServiceCategory(
    id: 6,
    label: 'Fretes',
    icon: LucideIcons.truck,
    background: AppColors.catFretesBg,
    foreground: AppColors.catFretesFg,
  ),
  const ServiceCategory(
    id: 7,
    label: 'Aulas',
    icon: LucideIcons.graduationCap,
    background: AppColors.catAulasBg,
    foreground: AppColors.catAulasFg,
  ),
  const ServiceCategory(
    id: 8,
    label: 'Foto',
    icon: LucideIcons.camera,
    background: AppColors.catFotoBg,
    foreground: AppColors.catFotoFg,
  ),
  const ServiceCategory(
    id: 9,
    label: 'Tech',
    icon: LucideIcons.code,
    background: AppColors.catTechBg,
    foreground: AppColors.catTechFg,
  ),
  const ServiceCategory(
    id: 10,
    label: 'Cuidador',
    icon: LucideIcons.heart,
    background: AppColors.catCuidadorBg,
    foreground: AppColors.catCuidadorFg,
  ),
  const ServiceCategory(
    id: 11,
    label: 'Pet',
    icon: LucideIcons.scissors,
    background: AppColors.catPetBg,
    foreground: AppColors.catPetFg,
  ),
  const ServiceCategory(
    id: 12,
    label: 'Reformas',
    icon: LucideIcons.wrench,
    background: AppColors.catReformasBg,
    foreground: AppColors.catReformasFg,
  ),
];

/// Categorias exibidas na tela de Emergências.
/// Porta fiel de `const EMG_CATS` em App.tsx.
final List<ServiceCategory> mockEmergencyCategories = [
  const ServiceCategory(
    id: 'all',
    label: 'Todos',
    icon: LucideIcons.flame,
    background: Colors.transparent,
    foreground: AppColors.emgTodos,
  ),
  const ServiceCategory(
    id: 'eletricista',
    label: 'Elétrico',
    icon: LucideIcons.zap,
    background: Colors.transparent,
    foreground: AppColors.emgEletrico,
  ),
  const ServiceCategory(
    id: 'encanador',
    label: 'Encanador',
    icon: LucideIcons.wrench,
    background: Colors.transparent,
    foreground: AppColors.emgEncanador,
  ),
  const ServiceCategory(
    id: 'chaveiro',
    label: 'Chaveiro',
    icon: LucideIcons.keyRound,
    background: Colors.transparent,
    foreground: AppColors.emgChaveiro,
  ),
  const ServiceCategory(
    id: 'guincho',
    label: 'Guincho',
    icon: LucideIcons.truck,
    background: Colors.transparent,
    foreground: AppColors.emgGuincho,
  ),
  const ServiceCategory(
    id: 'vidraceiro',
    label: 'Vidraceiro',
    icon: LucideIcons.monitor,
    background: Colors.transparent,
    foreground: AppColors.emgVidraceiro,
  ),
];

// ─────────────────────────────────────────────────────────────────────
// Sprint V4.2 — item 1: AMPLIAÇÃO das categorias (sem substituir nada).
//
// As categorias PRINCIPAIS (`mockCategories`) e as EXCLUSIVAS de cada
// módulo continuam existindo exatamente como antes. Aqui apenas
// montamos listas COMBINADas (principais + exclusivas), sem duplicar
// rótulos, para serem exibidas em: Todas as Categorias, Cadastro de
// Serviço, Social Presencial, Social Digital e Serviços Urgentes.
//
// Nenhuma categoria é removida ou alterada — só ampliamos onde as
// exclusivas aparecem.
// ─────────────────────────────────────────────────────────────────────

/// Junta duas listas de categorias removendo duplicatas por rótulo
/// (case-insensitive). As categorias principais vêm primeiro, na ordem
/// original; as exclusivas que ainda não existirem são acrescentadas ao
/// final.
List<ServiceCategory> mergeCategories(List<ServiceCategory> base, List<ServiceCategory> extra) {
  final seen = base.map((c) => c.label.toLowerCase()).toSet();
  final result = List<ServiceCategory>.from(base);
  for (final c in extra) {
    if (!seen.contains(c.label.toLowerCase())) {
      result.add(c);
      seen.add(c.label.toLowerCase());
    }
  }
  return result;
}

/// Todas as categorias exclusivas reunidas (Social Presencial + Social
/// Digital + Emergências, exceto o item "Todos" das emergências).
List<ServiceCategory> get allExclusiveCategories => [
      ...mockSocialPresencialCategories,
      ...mockSocialDigitalCategories,
      ...mockEmergencyCategories.where((c) => c.id != 'all'),
    ];

/// Lista para "Todas as Categorias" e "Cadastro de Serviço":
/// categorias principais + TODAS as exclusivas, sem duplicar rótulos.
/// É o ÚNICO lugar onde as exclusivas são adicionadas às principais —
/// nas demais telas cada grupo permanece como no original.
List<ServiceCategory> get allCategoriesCombined => mergeCategories(mockCategories, allExclusiveCategories);
