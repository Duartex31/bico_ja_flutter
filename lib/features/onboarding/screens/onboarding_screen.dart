import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/session_repository.dart';
import '../widgets/onboarding_slide.dart';

/// Onboarding — apresenta o app em 4 telas deslizáveis.
///
/// Porta fiel do layout de `OnboardingScreen` em App.tsx (ícone grande num
/// cartão colorido, título, descrição, indicadores em pílula e botões
/// Voltar/Próximo/Começar!). O conteúdo dos slides foi expandido de 3 para
/// 4 para cobrir os 4 pontos pedidos: apresentação, buscar profissionais
/// próximos, contratar serviços e trabalhar como profissional.
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onDone;

  const OnboardingScreen({super.key, required this.onDone});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _index = 0;

  static const _slides = [
    OnboardingSlide(
      icon: LucideIcons.sparkles,
      color: AppColors.primary,
      background: AppColors.accent,
      title: 'Bem-vindo ao Bico Já',
      description: 'Conectamos você a milhares de profissionais confiáveis, '
          'prontos para ajudar com o que você precisar.',
    ),
    OnboardingSlide(
      icon: LucideIcons.search,
      color: AppColors.primary,
      background: AppColors.accent,
      title: 'Encontre profissionais perto de você',
      description: 'Mais de 200 categorias de serviços. Profissionais '
          'verificados e avaliados pela comunidade em tempo real.',
    ),
    OnboardingSlide(
      icon: LucideIcons.calendarCheck,
      color: AppColors.secondary,
      background: Color(0xFFECFDF5),
      title: 'Contrate serviços com poucos toques',
      description: 'Peça um orçamento, converse pelo chat e acompanhe tudo '
          'até a conclusão. Pagamento só é liberado quando você aprovar.',
    ),
    OnboardingSlide(
      icon: LucideIcons.trendingUp,
      color: Color(0xFFCA8A04),
      background: Color(0xFFFEF9C3),
      title: 'Trabalhe como profissional autônomo',
      description: 'Cadastre seus serviços, receba pedidos perto de você e '
          'aumente sua renda no seu próprio horário.',
    ),
  ];

  bool get _isLast => _index == _slides.length - 1;

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  void _back() {
    _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  Future<void> _finish() async {
    await SessionRepository.instance.markOnboardingSeen();
    widget.onDone();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = _slides[_index];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Botão "Pular" no topo, direto pra tela de Auth.
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 20, top: 8),
                child: TextButton(
                  onPressed: _isLast ? null : _finish,
                  child: Text('Pular', style: AppTextStyles.bodyMediumMedium.copyWith(color: AppColors.mutedForeground)),
                ),
              ),
            ),

            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => _SlideContent(slide: _slides[i]),
              ),
            ),

            // Indicadores em pílula.
            Padding(
              padding: const EdgeInsets.only(bottom: 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 28 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? current.color : const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
            ),

            // Botões Voltar / Próximo / Começar!
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Row(
                children: [
                  if (_index > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _back,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE5E7EB), width: 2),
                          foregroundColor: const Color(0xFF4B5563),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text('Voltar', style: AppTextStyles.button.copyWith(color: const Color(0xFF4B5563))),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: current.color,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 4,
                        shadowColor: current.color.withValues(alpha: 0.4),
                      ),
                      child: Text(
                        _isLast ? 'Começar!' : 'Próximo',
                        style: AppTextStyles.button.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideContent extends StatelessWidget {
  final OnboardingSlide slide;
  const _SlideContent({required this.slide});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 144,
            height: 144,
            decoration: BoxDecoration(
              color: slide.background,
              borderRadius: BorderRadius.circular(32),
            ),
            child: Icon(slide.icon, size: 60, color: slide.color),
          ),
          const SizedBox(height: 32),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: AppTextStyles.h1.copyWith(fontWeight: FontWeight.w900, height: 1.25),
          ),
          const SizedBox(height: 12),
          Text(
            slide.description,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge.copyWith(color: AppColors.mutedForeground, height: 1.5),
          ),
        ],
      ),
    );
  }
}
