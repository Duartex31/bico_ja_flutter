import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/session_repository.dart';

/// Tela de abertura do app.
///
/// Porta fiel de `SplashScreen` em App.tsx: mesmo gradiente diagonal
/// azul→verde, mesmo cartão branco com o raio (Zap) em azul, mesmo texto
/// e os 3 pontinhos "pulando" no rodapé. A diferença é que aqui a
/// animação de entrada é real (fade + scale) e, ao final do delay,
/// verificamos a sessão do usuário para decidir a próxima tela.
class SplashScreen extends StatefulWidget {
  /// Chamado quando a splash termina, informando para onde navegar.
  final void Function(SessionDestination destination) onFinished;

  const SplashScreen({super.key, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // Logo: entra com leve "bounce" (scale 0.7 → 1.0) + fade-in.
    _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0, 0.7, curve: Curves.easeOutBack)),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0, 0.5, curve: Curves.easeOut)),
    );

    // Texto: entra logo depois, deslizando de baixo pra cima.
    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.35, 0.85, curve: Curves.easeOut)),
    );
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.35, 0.85, curve: Curves.easeOut)),
    );

    _controller.forward();
    _scheduleNavigation();
  }

  Future<void> _scheduleNavigation() async {
    // Mesmo tempo de exibição do protótipo original (2.5s).
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

    // ── Verificação de sessão do usuário ──
    // Fase 1: consulta local (SharedPreferences) via SessionRepository.
    // Fase 2: aqui entraria a validação de token/JWT contra o backend.
    final destination = await SessionRepository.instance.checkSession();
    if (!mounted) return;
    widget.onFinished(destination);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Gradiente diagonal azul → verde, igual ao original.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-0.6, -1),
                end: Alignment(0.6, 1),
                colors: [Color(0xFF1652F0), Color(0xFF0A2F8E), Color(0xFF00924A)],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),

          // Padrão de pontos sutil (grid) sobre o gradiente.
          const Positioned.fill(
            child: CustomPaint(painter: _DotGridPainter()),
          ),

          // Círculos translúcidos decorativos (top-right / bottom-left).
          Positioned(
            top: -60,
            right: -60,
            child: _GlowCircle(size: 288, opacity: 0.10),
          ),
          Positioned(
            bottom: -30,
            left: -30,
            child: _GlowCircle(size: 192, opacity: 0.10),
          ),

          // Conteúdo central.
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: const [
                          BoxShadow(color: Color(0x59000000), blurRadius: 60, offset: Offset(0, 24)),
                        ],
                      ),
                      child: const Icon(LucideIcons.zap, size: 52, color: AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FadeTransition(
                  opacity: _textFade,
                  child: SlideTransition(
                    position: _textSlide,
                    child: Column(
                      children: [
                        Text(
                          'Bico Já',
                          style: AppTextStyles.h1.copyWith(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Serviços na palma da mão',
                          style: AppTextStyles.bodyLargeMedium.copyWith(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Pontinhos "pulando" no rodapé.
          Positioned(
            bottom: 64,
            left: 0,
            right: 0,
            child: Center(child: _BouncingDots(fade: _textFade)),
          ),

          // Versão do app.
          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'v1.0.0',
                style: AppTextStyles.caption.copyWith(color: Colors.white.withValues(alpha: 0.3)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final double size;
  final double opacity;
  const _GlowCircle({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}

/// Três pontos que "pulam" em sequência — equivalente ao `animate-bounce`
/// com `animationDelay` escalonado no CSS original.
class _BouncingDots extends StatefulWidget {
  final Animation<double> fade;
  const _BouncingDots({required this.fade});

  @override
  State<_BouncingDots> createState() => _BouncingDotsState();
}

class _BouncingDotsState extends State<_BouncingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: widget.fade,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              final delay = i * 0.15;
              final t = ((_controller.value - delay) % 1.0).clamp(0.0, 1.0);
              final bounce = t < 0.5 ? Curves.easeOut.transform(t * 2) : Curves.easeIn.transform((1 - t) * 2);
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Transform.translate(
                  offset: Offset(0, -6 * bounce),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

/// Grid de pontos sutil sobre o gradiente, aproximando o
/// `radial-gradient(circle...) backgroundSize: 36px 36px` do CSS original.
class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.06);
    const spacing = 36.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
