import 'package:flutter/material.dart';

import '../core/audio/audio_service.dart';
import '../core/escopo.dart';
import '../core/theme/tema.dart';

/// Botão grande, com efeito de "afundar" e som ao tocar.
class BotaoToque extends StatefulWidget {
  const BotaoToque({
    super.key,
    required this.rotulo,
    required this.aoTocar,
    required this.child,
    this.cor = Colors.white,
    this.circular = false,
    this.som = true,
    this.destaque = false,
    this.margem = 10,
  });

  /// Descrição para leitores de tela e testes.
  final String rotulo;
  final VoidCallback? aoTocar;
  final Widget child;
  final Color cor;
  final bool circular;
  final bool som;

  /// Contorno amarelo grosso, usado para ajudar a criança.
  final bool destaque;
  final double margem;

  @override
  State<BotaoToque> createState() => _BotaoToqueState();
}

class _BotaoToqueState extends State<BotaoToque> {
  bool _apertado = false;

  void _apertar(bool v) => setState(() => _apertado = v);

  @override
  Widget build(BuildContext context) {
    final ativo = widget.aoTocar != null;
    return Semantics(
      button: true,
      enabled: ativo,
      label: widget.rotulo,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: ativo ? (_) => _apertar(true) : null,
        onTapCancel: ativo ? () => _apertar(false) : null,
        onTapUp: ativo ? (_) => _apertar(false) : null,
        onTap: ativo
            ? () {
                if (widget.som) Escopo.de(context).audio.efeito(Efeito.toque);
                widget.aoTocar!();
              }
            : null,
        child: AnimatedScale(
          scale: _apertado ? .92 : 1,
          duration: const Duration(milliseconds: 90),
          child: Container(
            padding: EdgeInsets.all(widget.margem),
            decoration: BoxDecoration(
              color: widget.cor,
              shape: widget.circular ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: widget.circular ? null : BorderRadius.circular(28),
              border: Border.all(
                color: widget.destaque ? Cores.sol : Cores.traco,
                width: widget.destaque ? 10 : 4,
              ),
              boxShadow: const [BoxShadow(color: Color(0x33000000), offset: Offset(0, 5))],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
