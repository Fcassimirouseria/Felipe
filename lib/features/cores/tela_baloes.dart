import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/audio/audio_service.dart';
import '../../core/escopo.dart';
import '../../core/learning/aprendizagem.dart';
import '../../core/theme/tema.dart';
import '../../widgets/grade_adaptavel.dart';
import '../../widgets/tela_base.dart';
import 'cores.dart';
import 'premiar.dart';

/// Jogo de caça às cores: estourar todos os balões da cor pedida.
class TelaBaloes extends StatefulWidget {
  const TelaBaloes({super.key, this.sorteio});

  final Random? sorteio;
  static const rodadas = 3;

  @override
  State<TelaBaloes> createState() => _TelaBaloesState();
}

class _TelaBaloesState extends State<TelaBaloes> with SingleTickerProviderStateMixin {
  late final Random _r = widget.sorteio ?? Random();
  late final AnimationController _balanco =
      AnimationController(vsync: this, duration: const Duration(seconds: 3));
  CorApp? _alvo;
  List<CorApp> _baloes = [];
  final Set<int> _estourados = {};
  int _rodada = 0;
  int _erros = 0;
  int _disparo = 0;
  bool _travado = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _novaRodada();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _balanco.stop();
    } else if (!_balanco.isAnimating) {
      _balanco.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _balanco.dispose();
    super.dispose();
  }

  void _instrucao() => Escopo.de(context).audio.falar(['baloes_${_alvo!.name}']);

  void _novaRodada() {
    final dados = Escopo.de(context).progresso.dados;
    final nivel = Aprendizagem.nivel(dados, 'baloes');
    final paleta = CorApp.doNivel(nivel);
    final ids = [for (final c in paleta) 'cor:${c.name}'];
    final anterior = _alvo == null ? null : 'cor:${_alvo!.name}';
    final alvo = CorApp.values
        .byName(Aprendizagem.sortear(ids, dados, _r, anterior: anterior).substring(4));
    final total = const [9, 12, 15][nivel - 1];
    final certos = nivel + 2;
    final outras = paleta.where((c) => c != alvo).toList()..shuffle(_r);
    final distratoras = outras.take(CorApp.opcoesDoNivel(nivel) - 1).toList();
    setState(() {
      _alvo = alvo;
      _baloes = [
        for (var i = 0; i < certos; i++) alvo,
        for (var i = 0; i < total - certos; i++) distratoras[i % distratoras.length],
      ]..shuffle(_r);
      _estourados.clear();
      _erros = 0;
      _travado = false;
    });
    _instrucao();
  }

  Future<void> _tocar(int i) async {
    if (_travado || _estourados.contains(i)) return;
    final escopo = Escopo.de(context);
    if (_baloes[i] != _alvo) {
      _erros++;
      escopo.audio.efeito(Efeito.tentar);
      escopo.audio.falar(['essa_${_baloes[i].name}', 'tente_1']);
      return;
    }
    escopo.audio.efeito(Efeito.pop);
    setState(() => _estourados.add(i));
    final faltam =
        [for (var k = 0; k < _baloes.length; k++) k].any((k) =>
            _baloes[k] == _alvo && !_estourados.contains(k));
    if (faltam) return;

    final semErro = _erros == 0;
    setState(() {
      _travado = true;
      _disparo++;
      _rodada++;
    });
    escopo.progresso.responder('baloes', 'cor:${_alvo!.name}', dePrimeira: semErro);
    final medalha = semErro ? escopo.progresso.ganharEstrelas(1) : null;
    await Future.wait([
      escopo.audio.falar(['elogio_${1 + _r.nextInt(5)}', if (medalha != null) 'medalha']),
      Future<void>.delayed(const Duration(milliseconds: 1600)),
    ]);
    if (!mounted) return;
    if (_rodada >= TelaBaloes.rodadas) {
      await Future.wait([
        concluirBrincadeira(escopo, 'baloes', estrelas: 2),
        Future<void>.delayed(const Duration(seconds: 3)),
      ]);
      if (mounted) Navigator.of(context).maybePop();
    } else {
      _novaRodada();
    }
  }

  @override
  Widget build(BuildContext context) {
    return TelaBase(
      titulo: 'Balões',
      disparo: _disparo,
      feliz: _travado,
      aoOuvirDeNovo: _alvo == null ? () {} : _instrucao,
      child: _baloes.isEmpty
          ? const SizedBox.shrink()
          : GradeAdaptavel(espaco: 8, children: [
              for (var i = 0; i < _baloes.length; i++) _balao(i),
            ]),
    );
  }

  Widget _balao(int i) {
    final estourado = _estourados.contains(i);
    return Semantics(
      button: true,
      label: estourado ? 'balão estourado' : 'balão ${_baloes[i].name}',
      child: GestureDetector(
        key: ValueKey('balao_${i}_${_baloes[i].name}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _tocar(i),
        child: AnimatedOpacity(
          opacity: estourado ? 0 : 1,
          duration: const Duration(milliseconds: 180),
          child: AnimatedBuilder(
            animation: _balanco,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, (i.isEven ? 1 : -1) * (_balanco.value * 8 - 4)),
              child: child,
            ),
            child: CustomPaint(painter: _Balao(_baloes[i].cor), size: Size.infinite),
          ),
        ),
      ),
    );
  }
}

class _Balao extends CustomPainter {
  _Balao(this.cor);
  final Color cor;

  @override
  void paint(Canvas canvas, Size s) {
    final corpo = Rect.fromLTWH(s.width * .12, s.height * .03, s.width * .76, s.height * .76);
    final traco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Cores.traco;
    final barbante = Path()
      ..moveTo(s.width * .5, s.height * .82)
      ..quadraticBezierTo(s.width * .38, s.height * .9, s.width * .52, s.height);
    canvas.drawPath(barbante, traco);
    final no = Path()
      ..moveTo(s.width * .5, s.height * .77)
      ..lineTo(s.width * .43, s.height * .85)
      ..lineTo(s.width * .57, s.height * .85)
      ..close();
    canvas.drawPath(no, Paint()..color = cor);
    canvas.drawPath(no, traco);
    canvas.drawOval(corpo, Paint()..color = cor);
    canvas.drawOval(corpo, traco);
    canvas.drawOval(
      Rect.fromLTWH(s.width * .25, s.height * .13, s.width * .13, s.height * .2),
      Paint()..color = const Color(0x66FFFFFF),
    );
  }

  @override
  bool shouldRepaint(_Balao antigo) => antigo.cor != cor;
}
