import 'dart:math';

import 'package:flutter/material.dart';

/// Chuva de estrelas e confetes. Toca uma vez cada vez que [disparo] muda.
class Celebracao extends StatefulWidget {
  const Celebracao({super.key, required this.disparo, required this.child});

  final int disparo;
  final Widget child;

  @override
  State<Celebracao> createState() => _CelebracaoState();
}

class _CelebracaoState extends State<Celebracao> with SingleTickerProviderStateMixin {
  late final AnimationController _anim =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));

  @override
  void didUpdateWidget(Celebracao antigo) {
    super.didUpdateWidget(antigo);
    if (widget.disparo != antigo.disparo) _anim.forward(from: 0);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      widget.child,
      IgnorePointer(
        child: AnimatedBuilder(
          animation: _anim,
          builder: (context, _) => _anim.isAnimating
              ? CustomPaint(painter: _Confetes(_anim.value, widget.disparo))
              : const SizedBox.shrink(),
        ),
      ),
    ]);
  }
}

class _Confetes extends CustomPainter {
  _Confetes(this.t, this.semente);
  final double t;
  final int semente;

  static const _cores = [
    Color(0xFFE53935), Color(0xFFFFC107), Color(0xFF43A047), Color(0xFF1E88E5), Color(0xFF8E24AA),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final r = Random(semente);
    for (var i = 0; i < 45; i++) {
      final x = r.nextDouble() * size.width;
      final y = -40 + (size.height + 80) * t * (.6 + r.nextDouble() * .8);
      final raio = 8 + r.nextDouble() * 12;
      final tinta = Paint()
        ..color = _cores[i % _cores.length].withValues(alpha: (1 - t * t).clamp(0, 1));
      final estrela = Path();
      for (var k = 0; k < 10; k++) {
        final a = -pi / 2 + k * pi / 5 + t * 4;
        final d = k.isEven ? raio : raio * .45;
        final ponto = Offset(x + d * cos(a), y + d * sin(a));
        k == 0 ? estrela.moveTo(ponto.dx, ponto.dy) : estrela.lineTo(ponto.dx, ponto.dy);
      }
      canvas.drawPath(estrela..close(), tinta);
    }
  }

  @override
  bool shouldRepaint(_Confetes antigo) => antigo.t != t;
}
