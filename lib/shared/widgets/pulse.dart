import 'package:flutter/material.dart';

/// Replica o efeito `animate-pulse` do Tailwind: opacidade oscilando
/// suavemente entre 1.0 e 0.4 em loop. Usado nos indicadores "online"
/// espalhados pelo app (StatusDot, banners de emergência, etc).
class PulseWidget extends StatefulWidget {
  final Widget child;
  final bool enabled;

  const PulseWidget({super.key, required this.child, this.enabled = true});

  @override
  State<PulseWidget> createState() => _PulseWidgetState();
}

class _PulseWidgetState extends State<PulseWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
    if (widget.enabled) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant PulseWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.enabled) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return FadeTransition(
      opacity: _controller.drive(Tween(begin: 1.0, end: 0.45)),
      child: widget.child,
    );
  }
}
