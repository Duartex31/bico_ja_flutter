import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../models/service_category.dart';

/// Categorias do Social Presencial (Sprint V4) — reaproveita os pares
/// de cor já existentes em `AppColors` (nenhuma paleta nova é criada;
/// algumas cores se repetem entre categorias, o que é aceitável, já
/// que o pedido é "usar as mesmas cores", não ter uma cor exclusiva
/// para cada categoria nova).
final List<ServiceCategory> mockSocialPresencialCategories = [
  const ServiceCategory(id: 'pintor', label: 'Pintor', icon: LucideIcons.paintbrush, background: AppColors.catPinturaBg, foreground: AppColors.catPinturaFg),
  const ServiceCategory(id: 'eletricista', label: 'Eletricista', icon: LucideIcons.zap, background: AppColors.catEletricoBg, foreground: AppColors.catEletricoFg),
  const ServiceCategory(id: 'encanador', label: 'Encanador', icon: LucideIcons.wrench, background: AppColors.catEncanadorBg, foreground: AppColors.catEncanadorFg),
  const ServiceCategory(id: 'pedreiro', label: 'Pedreiro', icon: LucideIcons.hammer, background: AppColors.catReformasBg, foreground: AppColors.catReformasFg),
  const ServiceCategory(id: 'diarista', label: 'Diarista', icon: LucideIcons.droplets, background: AppColors.catLimpezaBg, foreground: AppColors.catLimpezaFg),
  const ServiceCategory(id: 'jardineiro', label: 'Jardineiro', icon: LucideIcons.leaf, background: AppColors.catJardinagemBg, foreground: AppColors.catJardinagemFg),
  const ServiceCategory(id: 'chaveiro', label: 'Chaveiro', icon: LucideIcons.keyRound, background: AppColors.catTechBg, foreground: AppColors.catTechFg),
  const ServiceCategory(id: 'fretes', label: 'Fretes', icon: LucideIcons.truck, background: AppColors.catFretesBg, foreground: AppColors.catFretesFg),
  const ServiceCategory(id: 'montador', label: 'Montador', icon: LucideIcons.package2, background: AppColors.catAulasBg, foreground: AppColors.catAulasFg),
  const ServiceCategory(id: 'mecanico', label: 'Mecânico', icon: LucideIcons.car, background: AppColors.catCuidadorBg, foreground: AppColors.catCuidadorFg),
];

/// Categorias do Social Digital (Sprint V4) — mesmo princípio de reuso
/// de cores.
final List<ServiceCategory> mockSocialDigitalCategories = [
  const ServiceCategory(id: 'designer', label: 'Designer', icon: LucideIcons.palette, background: AppColors.catFotoBg, foreground: AppColors.catFotoFg),
  const ServiceCategory(id: 'programador', label: 'Programador', icon: LucideIcons.code, background: AppColors.catTechBg, foreground: AppColors.catTechFg),
  const ServiceCategory(id: 'editor_video', label: 'Editor de Vídeo', icon: LucideIcons.video, background: AppColors.catFotoBg, foreground: AppColors.catFotoFg),
  const ServiceCategory(id: 'social_media', label: 'Social Media', icon: LucideIcons.megaphone, background: AppColors.catCuidadorBg, foreground: AppColors.catCuidadorFg),
  const ServiceCategory(id: 'copywriter', label: 'Copywriter', icon: LucideIcons.penTool, background: AppColors.catAulasBg, foreground: AppColors.catAulasFg),
  const ServiceCategory(id: 'tradutor', label: 'Tradutor', icon: LucideIcons.languages, background: AppColors.catAulasBg, foreground: AppColors.catAulasFg),
  const ServiceCategory(id: 'professor', label: 'Professor', icon: LucideIcons.graduationCap, background: AppColors.catAulasBg, foreground: AppColors.catAulasFg),
  const ServiceCategory(id: 'marketing', label: 'Marketing', icon: LucideIcons.trendingUp, background: AppColors.catCuidadorBg, foreground: AppColors.catCuidadorFg),
  const ServiceCategory(id: 'consultoria', label: 'Consultoria', icon: LucideIcons.handshake, background: AppColors.catReformasBg, foreground: AppColors.catReformasFg),
  const ServiceCategory(id: 'ux_ui', label: 'UX/UI', icon: LucideIcons.layoutGrid, background: AppColors.catTechBg, foreground: AppColors.catTechFg),
  const ServiceCategory(id: 'motion_design', label: 'Motion Design', icon: LucideIcons.clapperboard, background: AppColors.catFotoBg, foreground: AppColors.catFotoFg),
];
