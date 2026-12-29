import 'dart:math';

import '../progress/progresso.dart';

/// Regras simples e previsíveis de adaptação, sem internet.
abstract final class Aprendizagem {
  static const nivelMaximo = 3;
  static const tamanhoJanela = 5;

  /// Quanto maior o peso, mais chance de o conteúdo ser perguntado.
  static double peso(DesempenhoItem? d) {
    if (d == null || d.recentes.isEmpty) return 2; // novidade
    final erros = d.recentes.where((v) => !v).length / d.recentes.length;
    if (d.dominado) return 0.4; // revisa de vez em quando
    return 1 + 3 * erros; // reforça o que ainda é difícil
  }

  /// Sorteia um id respeitando os pesos e sem repetir o [anterior].
  static String sortear(List<String> ids, Progresso p, Random r, {String? anterior}) {
    final opcoes = ids.length > 1 ? ids.where((i) => i != anterior).toList() : ids;
    final pesos = [for (final i in opcoes) peso(p.itens[i])];
    var alvo = r.nextDouble() * pesos.fold(0.0, (a, b) => a + b);
    for (var i = 0; i < opcoes.length; i++) {
      alvo -= pesos[i];
      if (alvo <= 0) return opcoes[i];
    }
    return opcoes.last;
  }

  static void registrar(Progresso p, String item, {required bool dePrimeira}) {
    final d = p.itens.putIfAbsent(item, DesempenhoItem.new);
    d.tentativas++;
    if (!dePrimeira) d.erros++;
    d.recentes.add(dePrimeira);
    if (d.recentes.length > 6) d.recentes.removeAt(0);
  }

  static int nivel(Progresso p, String atividade) =>
      (p.niveis[atividade] ?? 1).clamp(1, nivelMaximo);

  /// Sobe de nível com 4 acertos em 5 e desce (sem avisar) com 1 ou menos.
  static void ajustarNivel(Progresso p, String atividade, {required bool dePrimeira}) {
    final janela = p.janelas.putIfAbsent(atividade, () => [])..add(dePrimeira);
    if (janela.length < tamanhoJanela) return;
    final acertos = janela.where((v) => v).length;
    var n = nivel(p, atividade);
    if (acertos >= 4) n++;
    if (acertos <= 1) n--;
    p.niveis[atividade] = n.clamp(1, nivelMaximo);
    janela.clear();
  }
}
