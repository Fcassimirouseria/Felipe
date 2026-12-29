import 'package:flutter/material.dart';

import '../../core/audio/audio_service.dart';
import '../../core/escopo.dart';
import '../../core/theme/tema.dart';
import '../../widgets/botao_toque.dart';
import '../../widgets/duas_areas.dart';
import '../../widgets/grade_adaptavel.dart';
import '../../widgets/tela_base.dart';
import 'cores.dart';
import 'pinturas.dart';
import 'premiar.dart';

/// Pintura livre: escolha a cor e toque nas partes do desenho.
class TelaPintura extends StatefulWidget {
  const TelaPintura({super.key});

  @override
  State<TelaPintura> createState() => _TelaPinturaState();
}

class _TelaPinturaState extends State<TelaPintura> {
  CorApp _cor = CorApp.vermelho;
  int _indice = 0;
  int _disparo = 0;
  final Map<int, Map<int, CorApp>> _pintadas = {};
  final Set<int> _premiados = {};

  Desenho get _desenho => desenhos[_indice];
  Map<int, CorApp> get _atual => _pintadas.putIfAbsent(_indice, () => {});

  void _instrucao() => Escopo.de(context).audio.falar(['pintura_intro']);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _instrucao();
    });
  }

  void _pintar(Offset toque, double lado) {
    final p = toque / lado * 100;
    // Procura da frente para trás.
    for (var i = _desenho.regioes.length - 1; i >= 0; i--) {
      if (!_desenho.regioes[i].caminho().contains(p)) continue;
      final escopo = Escopo.de(context);
      setState(() => _atual[i] = _cor);
      escopo.audio.efeito(Efeito.pop);
      if (_atual.length == _desenho.regioes.length && _premiados.add(_indice)) {
        setState(() => _disparo++);
        concluirBrincadeira(escopo, 'pintura', estrelas: 2, fala: 'pintura_fim');
      }
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TelaBase(
      titulo: 'Pintar',
      disparo: _disparo,
      aoOuvirDeNovo: _instrucao,
      child: DuasAreas(
        alturaControles: 200,
        principal: Center(
          child: AspectRatio(
            aspectRatio: 1,
            child: LayoutBuilder(
              builder: (context, c) => GestureDetector(
                key: const ValueKey('tela_de_pintura'),
                onTapUp: (d) => _pintar(d.localPosition, c.maxWidth),
                child: CustomPaint(
                  size: Size.square(c.maxWidth),
                  painter: _Pintor(_desenho, Map.of(_atual)),
                ),
              ),
            ),
          ),
        ),
        controles: Column(children: [
          SizedBox(
            height: 56,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _acao('Outro desenho', Icons.skip_next_rounded,
                  () => setState(() => _indice = (_indice + 1) % desenhos.length)),
              const SizedBox(width: 20),
              _acao('Limpar', Icons.delete_rounded, () => setState(_atual.clear)),
            ]),
          ),
          const SizedBox(height: 8),
          Expanded(child: _paleta()),
          const SizedBox(height: 6),
        ]),
      ),
    );
  }

  Widget _paleta() => GradeAdaptavel(espaco: 8, children: [
        for (final c in CorApp.values)
          BotaoToque(
            key: ValueKey('tinta_${c.name}'),
            rotulo: 'tinta ${c.name}',
            circular: true,
            cor: c.cor,
            som: false,
            destaque: c == _cor,
            margem: 2,
            aoTocar: () {
              setState(() => _cor = c);
              Escopo.de(context).audio.falar(['cor_${c.name}']);
            },
            child: const SizedBox.shrink(),
          ),
      ]);

  Widget _acao(String rotulo, IconData icone, VoidCallback f) => SizedBox.square(
        dimension: 56,
        child: BotaoToque(
          rotulo: rotulo,
          circular: true,
          margem: 6,
          aoTocar: f,
          child: FittedBox(child: Icon(icone, color: Cores.traco)),
        ),
      );
}

class _Pintor extends CustomPainter {
  _Pintor(this.desenho, this.cores);
  final Desenho desenho;
  final Map<int, CorApp> cores;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 100, 100), const Radius.circular(6)),
      Paint()..color = const Color(0xFFFFF6E5),
    );
    final traco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeJoin = StrokeJoin.round
      ..color = Cores.traco;
    for (var i = 0; i < desenho.regioes.length; i++) {
      final caminho = desenho.regioes[i].caminho();
      canvas.drawPath(caminho, Paint()..color = cores[i]?.cor ?? Colors.white);
      canvas.drawPath(caminho, traco);
    }
  }

  @override
  bool shouldRepaint(_Pintor antigo) => true;
}
