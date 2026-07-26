import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../data/models/enums.dart';

/// Selo premium de nível (Sprint V4.2 — item 7). Emblema desenhado via
/// `CustomPaint` (sem depender de assets externos), no formato de um
/// escudo/medalha com gradiente metálico ou de gema, brilho superior e
/// a letra "B" (de Bico Já) em destaque no centro.
///
/// Cada nível (Bronze, Prata, Ouro, Diamante, Rubi) tem cores próprias
/// (`ProfessionalLevel.gradientLight/gradientDark`), acabamento premium
/// e identidade imediata. Usado em perfil, cards, chat, Social,
/// histórico e solicitações — nos mesmos pontos do `LevelBadge`.
class PremiumLevelBadge extends StatelessWidget {
  final ProfessionalLevel level;
  final double size;

  const PremiumLevelBadge({super.key, required this.level, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _BadgePainter(level)),
    );
  }
}

class _BadgePainter extends CustomPainter {
  final ProfessionalLevel level;
  _BadgePainter(this.level);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // ── Escudo/medalha (hexágono arredondado, orientação vertical) ──
    final shield = _shieldPath(w, h);

    // Sombra externa (profundidade).
    canvas.drawShadow(shield, Colors.black.withValues(alpha: 0.35), w * 0.06, false);

    // Anel externo (borda metálica escura).
    final ringPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = level.gradientDark;
    canvas.drawPath(shield, ringPaint);

    // Corpo com gradiente (claro no topo → escuro na base).
    final bodyPath = _shieldPath(w, h, inset: w * 0.09);
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [level.gradientLight, level.color, level.gradientDark],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(bodyPath, bodyPaint);

    // Brilho superior (glare) — arco claro translúcido no topo.
    final glarePath = Path();
    glarePath.addOval(Rect.fromCenter(center: Offset(w / 2, h * 0.32), width: w * 0.62, height: h * 0.34));
    final glarePaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.white.withValues(alpha: 0.55), Colors.white.withValues(alpha: 0.0)],
      ).createShader(Rect.fromCenter(center: Offset(w / 2, h * 0.32), width: w * 0.62, height: h * 0.34));
    canvas.save();
    canvas.clipPath(bodyPath);
    canvas.drawPath(glarePath, glarePaint);
    canvas.restore();

    // ── Letra "B" central ──
    // O escudo tem uma ponta inferior, então o centro VISUAL da parte
    // larga fica um pouco acima do centro geométrico — subimos o "B"
    // para ~44% da altura para ele ficar bem enquadrado e não encostar
    // na ponta nem nas estrelas.
    final tp = TextPainter(
      text: TextSpan(
        text: 'B',
        style: TextStyle(
          fontSize: h * 0.46,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          height: 1.0,
          shadows: [
            Shadow(color: level.gradientDark.withValues(alpha: 0.8), offset: const Offset(0, 1), blurRadius: 2),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, h * 0.42 - tp.height / 2));

    // Pequenas "estrelas" de nível na base (1 a 5) — apenas em selos
    // maiores (perfil, ranking). Em selos pequenos (cards, chat) elas
    // apertariam o "B", então são omitidas; a cor já identifica o nível.
    if (w >= 32) {
      final stars = level.rank + 1;
      final starY = h * 0.82;
      final gap = w * 0.12;
      final startX = w / 2 - (stars - 1) * gap / 2;
      final starPaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
      for (var i = 0; i < stars; i++) {
        _drawStar(canvas, Offset(startX + i * gap, starY), w * 0.035, starPaint);
      }
    }
  }

  /// Escudo em forma de hexágono vertical de cantos arredondados.
  Path _shieldPath(double w, double h, {double inset = 0}) {
    final cx = w / 2;
    final rectW = w - inset * 2;
    final rectH = h - inset * 2;
    final left = inset;
    final top = inset;
    final path = Path();
    // Pontos de um "brasão": topo reto arredondado + ponta inferior.
    path.moveTo(left + rectW * 0.5, top);
    path.lineTo(left + rectW, top + rectH * 0.28);
    path.lineTo(left + rectW, top + rectH * 0.62);
    path.quadraticBezierTo(left + rectW, top + rectH * 0.8, cx, top + rectH);
    path.quadraticBezierTo(left, top + rectH * 0.8, left, top + rectH * 0.62);
    path.lineTo(left, top + rectH * 0.28);
    path.close();
    return path;
  }

  void _drawStar(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 5; i++) {
      final outer = i * 2 * math.pi / 5 - math.pi / 2;
      final inner = outer + math.pi / 5;
      final ox = c.dx + r * math.cos(outer);
      final oy = c.dy + r * math.sin(outer);
      final ix = c.dx + r * 0.45 * math.cos(inner);
      final iy = c.dy + r * 0.45 * math.sin(inner);
      if (i == 0) {
        path.moveTo(ox, oy);
      } else {
        path.lineTo(ox, oy);
      }
      path.lineTo(ix, iy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BadgePainter oldDelegate) => oldDelegate.level != level;
}
