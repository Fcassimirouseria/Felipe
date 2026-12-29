import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/audio/audio_service.dart';
import '../../core/escopo.dart';
import '../../core/learning/aprendizagem.dart';
import '../../widgets/botao_toque.dart';
import '../../widgets/duas_areas.dart';
import '../../widgets/grade_adaptavel.dart';
import '../../widgets/tela_base.dart';
import 'cores.dart';
import 'premiar.dart';
import 'rodada.dart';

/// "Encontre a cor" e "Qual é a cor desta coisa?". Rodadas de 5 perguntas.
/// Errar nunca tira nada; depois de dois erros a resposta é destacada.
class TelaEscolha extends StatefulWidget {
  const TelaEscolha({super.key, required this.comObjetos, this.sorteio});

  final bool comObjetos;
  final Random? sorteio;

  static const perguntasPorRodada = 5;

  @override
  State<TelaEscolha> createState() => _TelaEscolhaState();
}

class _TelaEscolhaState extends State<TelaEscolha> {
  late final _gerador =
      GeradorPerguntas(comObjetos: widget.comObjetos, sorteio: widget.sorteio);
  final _r = Random();
  Pergunta? _pergunta;
  int _numero = 0;
  int _erros = 0;
  bool _acertou = false;
  int _disparo = 0;

  String get _atividade => widget.comObjetos ? 'objetos' : 'encontrar';

  String get _falaDaPergunta => widget.comObjetos
      ? 'pergunta_${_pergunta!.objeto}'
      : 'encontre_${_pergunta!.correta.name}';

  void _instrucao() => Escopo.de(context).audio.falar([_falaDaPergunta]);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _nova(intro: widget.comObjetos ? 'objetos_intro' : null);
    });
  }

  void _nova({String? intro}) {
    final escopo = Escopo.de(context);
    final dados = escopo.progresso.dados;
    setState(() {
      _pergunta = _gerador.criar(dados, Aprendizagem.nivel(dados, _atividade));
      _erros = 0;
      _acertou = false;
    });
    escopo.audio.falar([?intro, _falaDaPergunta]);
  }

  Future<void> _responder(CorApp c) async {
    final p = _pergunta!;
    if (_acertou) return;
    final escopo = Escopo.de(context);
    if (c != p.correta) {
      setState(() => _erros++);
      escopo.audio.efeito(Efeito.tentar);
      escopo.audio.falar(widget.comObjetos
          ? ['tente_${1 + _r.nextInt(3)}']
          : ['essa_${c.name}', 'tente_${1 + _r.nextInt(3)}']);
      return;
    }

    final dePrimeira = _erros == 0;
    setState(() {
      _acertou = true;
      _disparo++;
      _numero++;
    });
    escopo.progresso.responder(_atividade, p.item, dePrimeira: dePrimeira);
    final medalha = dePrimeira ? escopo.progresso.ganharEstrelas(1) : null;
    escopo.audio.efeito(Efeito.acerto);
    await Future.wait([
      escopo.audio.falar([
        'elogio_${1 + _r.nextInt(5)}',
        if (widget.comObjetos) 'resposta_${p.objeto}',
        if (medalha != null) 'medalha',
      ]),
      Future<void>.delayed(const Duration(milliseconds: 1600)),
    ]);
    if (!mounted) return;
    if (_numero >= TelaEscolha.perguntasPorRodada) {
      setState(() => _disparo++);
      await Future.wait([
        concluirBrincadeira(escopo, _atividade, estrelas: 1),
        Future<void>.delayed(const Duration(seconds: 3)),
      ]);
      if (mounted) Navigator.of(context).maybePop();
    } else {
      _nova();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _pergunta;
    return TelaBase(
      titulo: widget.comObjetos ? 'Coisas e cores' : 'Encontre a cor',
      disparo: _disparo,
      feliz: _acertou,
      aoOuvirDeNovo: _instrucao,
      child: p == null
          ? const SizedBox.shrink()
          : Column(children: [
              _andamento(),
              const SizedBox(height: 8),
              Expanded(
                child: p.objeto == null
                    ? _opcoes(p)
                    : DuasAreas(
                        principal: Center(
                            child: Image.asset('assets/imagens/objetos/${p.objeto}.png')),
                        controles: _opcoes(p),
                      ),
              ),
              const SizedBox(height: 8),
            ]),
    );
  }

  Widget _opcoes(Pergunta p) => GradeAdaptavel(children: [
        for (final c in p.opcoes)
          BotaoToque(
            key: ValueKey('opcao_${c.name}'),
            rotulo: c.name,
            circular: true,
            cor: c.cor,
            som: false,
            destaque: c == p.correta && (_acertou || _erros >= 2),
            aoTocar: () => _responder(c),
            child: c == p.correta && _acertou
                ? const FittedBox(child: Icon(Icons.check_rounded, color: Colors.black54))
                : const SizedBox.shrink(),
          ),
      ]);

  Widget _andamento() => Semantics(
        label: '$_numero de ${TelaEscolha.perguntasPorRodada}',
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < TelaEscolha.perguntasPorRodada; i++)
            Icon(i < _numero ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 30, color: i < _numero ? const Color(0xFFF9A825) : Colors.black26),
        ]),
      );
}
