import 'dart:math';

import '../../core/learning/aprendizagem.dart';
import '../../core/progress/progresso.dart';
import 'cores.dart';

/// Uma pergunta de múltipla escolha.
class Pergunta {
  Pergunta({required this.item, required this.correta, required this.opcoes, this.objeto});

  /// Chave usada no registro de desempenho, ex.: "cor:azul".
  final String item;
  final CorApp correta;
  final List<CorApp> opcoes;
  final String? objeto;
}

/// Cria perguntas "Encontre a cor" e "Qual é a cor do objeto?".
class GeradorPerguntas {
  GeradorPerguntas({required this.comObjetos, Random? sorteio}) : _r = sorteio ?? Random();

  final bool comObjetos;
  final Random _r;
  String? _anterior;

  Pergunta criar(Progresso p, int nivel) {
    final paleta = CorApp.doNivel(nivel);
    final candidatos = comObjetos
        ? [
            for (final e in corDoObjeto.entries)
              if (paleta.contains(e.value)) 'obj:${e.key}'
          ]
        : [for (final c in paleta) 'cor:${c.name}'];
    final item = Aprendizagem.sortear(candidatos, p, _r, anterior: _anterior);
    _anterior = item;
    final nome = item.substring(4);
    final correta = comObjetos ? corDoObjeto[nome]! : CorApp.values.byName(nome);
    final erradas = paleta.where((c) => c != correta).toList()..shuffle(_r);
    final opcoes = [correta, ...erradas.take(CorApp.opcoesDoNivel(nivel) - 1)]..shuffle(_r);
    return Pergunta(
        item: item, correta: correta, opcoes: opcoes, objeto: comObjetos ? nome : null);
  }
}
