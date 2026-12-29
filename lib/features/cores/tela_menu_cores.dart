import 'package:flutter/material.dart';

import '../../core/escopo.dart';
import '../../core/navigation/rotas.dart';
import '../../core/theme/tema.dart';
import '../../widgets/botao_toque.dart';
import '../../widgets/grade_adaptavel.dart';
import '../../widgets/tela_base.dart';
import 'atividades.dart';

class TelaMenuCores extends StatelessWidget {
  const TelaMenuCores({super.key});

  @override
  Widget build(BuildContext context) {
    final escopo = Escopo.de(context);
    return TelaBase(
      titulo: 'Cores',
      aoOuvirDeNovo: () => escopo.audio.falar(['escolha']),
      child: ListenableBuilder(
        listenable: Listenable.merge([escopo.progresso, escopo.configuracoes]),
        builder: (context, _) => GradeAdaptavel(children: [
          for (final a in AtividadeCores.values) _botao(context, a),
        ]),
      ),
    );
  }

  Widget _botao(BuildContext context, AtividadeCores a) {
    final escopo = Escopo.de(context);
    final aberta = a.liberada(escopo.progresso.estrelas, tudo: escopo.configuracoes.liberarTudo);
    return BotaoToque(
      key: ValueKey('atividade_${a.name}'),
      rotulo: aberta ? a.titulo : '${a.titulo}, bloqueada',
      cor: aberta ? Colors.white : const Color(0xFFE4E4E4),
      aoTocar: () {
        if (aberta) {
          Navigator.pushNamed(context, Rotas.atividade(a));
        } else {
          escopo.audio.falar(['bloqueado']);
        }
      },
      child: FittedBox(
        child: Column(children: [
          Icon(aberta ? a.icone : Icons.lock_rounded,
              size: 80, color: aberta ? Cores.coral : Colors.black38),
          Text(aberta ? a.titulo : '★ ${a.estrelasNecessarias}',
              style: Theme.of(context).textTheme.titleLarge),
        ]),
      ),
    );
  }
}
