import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/provider.dart';
import '../../../shared/widgets/avatar.dart';

/// Tela de sucesso após confirmar a solicitação — porta fiel do bloco
/// `if (done) return (...)` em `ServiceRequestScreen` no App.tsx.
class RequestSuccessView extends StatelessWidget {
  final Provider provider;
  final String date;
  final String time;
  final AppMode mode;
  final VoidCallback onTrackInChat;

  const RequestSuccessView({
    super.key,
    required this.provider,
    required this.date,
    required this.time,
    required this.mode,
    required this.onTrackInChat,
  });

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Data e Hora', '$date às $time'),
      ('Modalidade', mode == AppMode.remoto ? 'Remoto (online)' : 'Presencial'),
      ('Valor estimado', provider.price),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: const BoxDecoration(color: Color(0xFFF0FDF4), shape: BoxShape.circle),
                child: const Icon(LucideIcons.circleCheck, size: 56, color: AppColors.secondary),
              ),
              const SizedBox(height: 24),
              Text('Solicitação Enviada!',
                  textAlign: TextAlign.center, style: AppTextStyles.h1.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(
                'O profissional receberá sua solicitação e confirmará em breve pelo chat.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground, height: 1.5),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AvatarWidget(photoId: provider.photo, size: 44),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                provider.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900),
                              ),
                              Text(
                                provider.profession,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    for (final r in rows)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(r.$1, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(
                                r.$2,
                                textAlign: TextAlign.right,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmallMedium.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Aviso da Garantia Bico Já (item 4) — clicável, abre a
              // tela explicativa da garantia.
              GestureDetector(
                onTap: () => context.push(AppRoutes.guarantee),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.shieldCheck, size: 20, color: AppColors.secondary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Serviço protegido pela Garantia Bico Já.',
                              style: AppTextStyles.bodySmallMedium.copyWith(fontWeight: FontWeight.w800, color: const Color(0xFF166534)),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Toque para saber como funciona.',
                              style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF16A34A), fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      const Icon(LucideIcons.chevronRight, size: 16, color: Color(0xFF16A34A)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: onTrackInChat,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: Text('Acompanhar no Chat', style: AppTextStyles.button.copyWith(color: Colors.white)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
