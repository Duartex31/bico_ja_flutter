import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/repositories.dart';

/// Tutorial geral do app (Sprint — 3ª solicitação): mostrado APENAS na
/// primeira vez que o usuário entra no aplicativo. Explica, em um
/// carrossel, como pedir um serviço, como se tornar profissional e como
/// usar o Social. Ao concluir/pular, marca `hasSeenTutorial` para nunca
/// mais aparecer automaticamente.
///
/// É exibido como um overlay por cima da Home (não é uma rota de
/// navegação), para poder cobrir a primeira tela sem alterar o fluxo
/// de sessão existente.
class AppTutorialOverlay extends StatefulWidget {
  final VoidCallback onFinished;

  const AppTutorialOverlay({super.key, required this.onFinished});

  @override
  State<AppTutorialOverlay> createState() => _AppTutorialOverlayState();
}

class _AppTutorialOverlayState extends State<AppTutorialOverlay> {
  final _controller = PageController();
  int _page = 0;

  static const _pages = [
    (
      icon: LucideIcons.handshake,
      color: Color(0xFF1652F0),
      title: 'Bem-vindo ao Bico Já',
      body: 'Conectamos você a profissionais de confiança para qualquer serviço, '
          'presencial ou digital. Veja como aproveitar o app em 3 passos.',
    ),
    (
      icon: LucideIcons.search,
      color: Color(0xFF00924A),
      title: 'Como pedir um serviço',
      body: 'Busque pela categoria ou use os filtros para encontrar o profissional '
          'ideal. Abra o perfil, converse pelo chat e confirme a contratação — o '
          'valor e a taxa aparecem antes de você fechar. Todo serviço é protegido '
          'pela Garantia Bico Já.',
    ),
    (
      icon: LucideIcons.briefcase,
      color: Color(0xFF7C3AED),
      title: 'Como se tornar profissional',
      body: 'No seu Perfil, toque em "Quero me tornar um Prestador" e conclua o '
          'cadastro. Você já começa a usar o modo Prestador na hora — a verificação '
          'de identidade corre em segundo plano. Depois é só receber solicitações e '
          'evoluir no Ranking.',
    ),
    (
      icon: LucideIcons.users,
      color: Color(0xFF0EA5E9),
      title: 'Como usar o Social',
      body: 'No Social você publica uma oportunidade e recebe propostas — ou, como '
          'prestador, encontra trabalhos. Alterne entre as abas Presencial e Digital '
          'conforme o seu modo de atuação.',
    ),
  ];

  bool get _isLast => _page == _pages.length - 1;

  Future<void> _finish() async {
    await SessionRepository.instance.markTutorialSeen();
    widget.onFinished();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.55),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: _finish,
                  child: Text('Pular', style: AppTextStyles.bodyMediumMedium.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Expanded(
                        child: PageView.builder(
                          controller: _controller,
                          onPageChanged: (i) => setState(() => _page = i),
                          itemCount: _pages.length,
                          itemBuilder: (context, i) {
                            final p = _pages[i];
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 96,
                                  height: 96,
                                  decoration: BoxDecoration(color: p.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(28)),
                                  child: Icon(p.icon, size: 44, color: p.color),
                                ),
                                const SizedBox(height: 24),
                                Text(p.title, textAlign: TextAlign.center, style: AppTextStyles.h1.copyWith(fontWeight: FontWeight.w900)),
                                const SizedBox(height: 12),
                                Text(
                                  p.body,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground, height: 1.6),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Indicadores de página.
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < _pages.length; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == _page ? 22 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: i == _page ? AppColors.primary : const Color(0xFFD1D5DB),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_isLast) {
                              _finish();
                            } else {
                              _controller.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            elevation: 0,
                          ),
                          child: Text(_isLast ? 'Começar a usar' : 'Próximo', style: AppTextStyles.button.copyWith(color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
