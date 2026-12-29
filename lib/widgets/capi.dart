import 'package:flutter/material.dart';

import '../core/escopo.dart';

/// Mascote animado: respira, pisca e mexe a boca enquanto a narração toca.
class Capi extends StatefulWidget {
  const Capi({super.key, this.feliz = false, this.aoTocar});

  final bool feliz;
  final VoidCallback? aoTocar;

  static const imagens = ['capi', 'capi_piscando', 'capi_falando', 'capi_feliz'];

  @override
  State<Capi> createState() => _CapiState();
}

class _CapiState extends State<Capi> with SingleTickerProviderStateMixin {
  late final AnimationController _ciclo =
      AnimationController(vsync: this, duration: const Duration(seconds: 4));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final nome in Capi.imagens) {
      precacheImage(AssetImage('assets/imagens/mascote/$nome.png'), context);
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _ciclo.stop();
    } else if (!_ciclo.isAnimating) {
      _ciclo.repeat();
    }
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final falando = Escopo.de(context).audio.falando;
    return Semantics(
      label: 'Capi, a capivara',
      image: true,
      child: GestureDetector(
        onTap: widget.aoTocar,
        child: AnimatedBuilder(
          animation: Listenable.merge([_ciclo, falando]),
          builder: (context, _) {
            final t = _ciclo.value;
            var nome = widget.feliz ? 'capi_feliz' : 'capi';
            if (!widget.feliz && t > .95) nome = 'capi_piscando';
            if (falando.value && (t * 20).floor().isOdd) nome = 'capi_falando';
            final onda = (t < .5 ? t : 1 - t) * 2; // vai e volta de 0 a 1
            return Transform.scale(
              scale: 1 + .03 * Curves.easeInOut.transform(onda),
              alignment: Alignment.bottomCenter,
              child: Image.asset('assets/imagens/mascote/$nome.png',
                  fit: BoxFit.contain, gaplessPlayback: true),
            );
          },
        ),
      ),
    );
  }
}
