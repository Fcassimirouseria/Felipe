import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/audio/audio_service.dart';
import '../../core/escopo.dart';
import '../../core/theme/tema.dart';
import '../../widgets/botao_toque.dart';
import '../../widgets/duas_areas.dart';
import '../../widgets/grade_adaptavel.dart';
import '../../widgets/tela_base.dart';
import 'cores.dart';
import 'premiar.dart';

/// Primeiro a criança descobre as três misturas; depois a Capi desafia:
/// "Agora faça a cor verde".
class TelaMistura extends StatefulWidget {
  const TelaMistura({super.key});

  @override
  State<TelaMistura> createState() => _TelaMisturaState();
}

class _TelaMisturaState extends State<TelaMistura> {
  final List<CorApp> _potes = [];
  final Set<CorApp> _descobertas = {};
  final List<CorApp> _desafios = [CorApp.laranja, CorApp.verde, CorApp.roxo]..shuffle(Random());
  CorApp? _resultado;
  CorApp? _pedido;
  int _feitos = 0;
  int _errosNoDesafio = 0;
  int _disparo = 0;
  bool _travado = false;

  void _instrucao() => Escopo.de(context)
      .audio
      .falar([_pedido == null ? 'mistura_intro' : 'faca_${_pedido!.name}']);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _instrucao();
    });
  }

  Future<void> _escolher(CorApp c) async {
    if (_travado || (_potes.length == 1 && _potes.contains(c))) return;
    final escopo = Escopo.de(context);
    setState(() {
      if (_potes.length == 2) {
        _potes.clear();
        _resultado = null;
      }
      _potes.add(c);
    });
    if (_potes.length < 2) {
      escopo.audio.falar(['cor_${c.name}', 'mistura_outra']);
      return;
    }

    final r = misturar(_potes[0], _potes[1])!;
    setState(() {
      _resultado = r;
      _travado = true;
    });
    escopo.audio.efeito(Efeito.mistura);
    escopo.progresso.descobriuMistura(r.name);
    _descobertas.add(r);

    final pedido = _pedido;
    final falas = <String>['mix_${r.name}'];
    var terminou = false;
    if (pedido != null) {
      if (r == pedido) {
        escopo.progresso.responder('mistura', 'mix:${r.name}', dePrimeira: _errosNoDesafio == 0);
        if (_errosNoDesafio == 0) escopo.progresso.ganharEstrelas(1);
        _errosNoDesafio = 0;
        _feitos++;
        falas.add('elogio_1');
        setState(() => _disparo++);
        terminou = _feitos >= _desafios.length;
        if (!terminou) _pedido = _desafios[_feitos];
      } else {
        _errosNoDesafio++;
        falas.add('tente_2');
      }
    } else if (_descobertas.length == 3) {
      falas.add('mistura_todas');
      _pedido = _desafios.first;
      setState(() => _disparo++);
    }
    if (_pedido != null && !terminou) falas.add('faca_${_pedido!.name}');

    await Future.wait([
      escopo.audio.falar(falas),
      Future<void>.delayed(const Duration(milliseconds: 1800)),
    ]);
    if (!mounted) return;
    if (terminou) {
      setState(() => _disparo++);
      await Future.wait([
        concluirBrincadeira(escopo, 'mistura', estrelas: 2),
        Future<void>.delayed(const Duration(seconds: 3)),
      ]);
      if (mounted) Navigator.of(context).maybePop();
      return;
    }
    setState(() => _travado = false);
  }

  Color get _corDaTigela =>
      _resultado?.cor ?? (_potes.isEmpty ? Colors.white : _potes.first.cor);

  @override
  Widget build(BuildContext context) {
    return TelaBase(
      titulo: 'Misturar',
      disparo: _disparo,
      aoOuvirDeNovo: _instrucao,
      child: DuasAreas(
        alturaControles: 120,
        principal: Center(
          child: AspectRatio(
            aspectRatio: 1,
            child: AnimatedContainer(
              key: const ValueKey('tigela'),
              duration: const Duration(milliseconds: 900),
              decoration: BoxDecoration(
                color: _corDaTigela,
                shape: BoxShape.circle,
                border: Border.all(color: Cores.traco, width: 8),
              ),
              child: _pedido == null
                  ? null
                  // Mostra a cor pedida em um cantinho, para quem está sem som.
                  : Align(
                      alignment: Alignment.topRight,
                      child: CircleAvatar(
                        radius: 26,
                        backgroundColor: Cores.traco,
                        child: CircleAvatar(radius: 22, backgroundColor: _pedido!.cor),
                      ),
                    ),
            ),
          ),
        ),
        controles: GradeAdaptavel(children: [
          for (final c in CorApp.primarias)
            BotaoToque(
              key: ValueKey('pote_${c.name}'),
              rotulo: 'tinta ${c.name}',
              cor: c.cor,
              som: false,
              destaque: _potes.contains(c),
              aoTocar: () => _escolher(c),
              child: const FittedBox(
                  child: Icon(Icons.water_drop_rounded, color: Colors.white70)),
            ),
        ]),
      ),
    );
  }
}
