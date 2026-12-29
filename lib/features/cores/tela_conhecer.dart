import 'package:flutter/material.dart';

import '../../core/escopo.dart';
import '../../widgets/botao_toque.dart';
import '../../widgets/grade_adaptavel.dart';
import '../../widgets/tela_base.dart';
import 'cores.dart';
import 'premiar.dart';

/// Toque em cada cor para ouvir o nome.
class TelaConhecer extends StatefulWidget {
  const TelaConhecer({super.key});

  @override
  State<TelaConhecer> createState() => _TelaConhecerState();
}

class _TelaConhecerState extends State<TelaConhecer> {
  final Set<CorApp> _tocadas = {};
  int _disparo = 0;

  void _instrucao() => Escopo.de(context).audio.falar(['conhecer']);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _instrucao();
    });
  }

  void _tocar(CorApp c) {
    final escopo = Escopo.de(context);
    escopo.progresso.ouviuCor(c.name);
    final completou = _tocadas.add(c) && _tocadas.length == CorApp.values.length;
    if (completou) {
      setState(() => _disparo++);
      concluirBrincadeira(escopo, 'conhecer', estrelas: 2, fala: 'conhecer_fim');
    } else {
      setState(() {});
      escopo.audio.falar(['cor_${c.name}']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TelaBase(
      titulo: 'Conhecer',
      disparo: _disparo,
      aoOuvirDeNovo: _instrucao,
      child: GradeAdaptavel(children: [
        for (final c in CorApp.values)
          BotaoToque(
            key: ValueKey('cor_${c.name}'),
            rotulo: c.name,
            circular: true,
            cor: c.cor,
            som: false,
            aoTocar: () => _tocar(c),
            child: _tocadas.contains(c)
                ? FittedBox(
                    child: Icon(Icons.star_rounded,
                        color: c == CorApp.branco || c == CorApp.amarelo
                            ? Colors.black45
                            : Colors.white))
                : const SizedBox.shrink(),
          ),
      ]),
    );
  }
}
