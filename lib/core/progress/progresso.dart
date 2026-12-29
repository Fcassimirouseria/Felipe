/// Modelos de desempenho. Dart puro (sem Flutter) para facilitar os testes.
class DesempenhoItem {
  DesempenhoItem({this.tentativas = 0, this.erros = 0, List<bool>? recentes})
      : recentes = recentes ?? [];

  int tentativas;
  int erros;

  /// Últimos resultados (acerto de primeira), do mais antigo ao mais novo.
  final List<bool> recentes;

  bool get dominado => recentes.length >= 3 && recentes.skip(recentes.length - 3).every((v) => v);

  Map<String, Object> paraJson() => {'t': tentativas, 'e': erros, 'r': recentes};

  factory DesempenhoItem.deJson(Map<String, dynamic> j) => DesempenhoItem(
        tentativas: j['t'] as int? ?? 0,
        erros: j['e'] as int? ?? 0,
        recentes: (j['r'] as List?)?.cast<bool>().toList(),
      );
}

class Progresso {
  int estrelas = 0;
  final Map<String, DesempenhoItem> itens = {};

  /// Nível atual (1 a 3) de cada atividade.
  final Map<String, int> niveis = {};
  final Map<String, List<bool>> janelas = {};

  /// Quantas vezes cada atividade foi concluída.
  final Map<String, int> concluidas = {};
  final Set<String> coresOuvidas = {};
  final Set<String> misturas = {};

  Map<String, Object> paraJson() => {
        'estrelas': estrelas,
        'itens': itens.map((k, v) => MapEntry(k, v.paraJson())),
        'niveis': niveis,
        'janelas': janelas,
        'concluidas': concluidas,
        'coresOuvidas': coresOuvidas.toList(),
        'misturas': misturas.toList(),
      };

  static Progresso deJson(Map<String, dynamic> j) {
    final p = Progresso()..estrelas = j['estrelas'] as int? ?? 0;
    (j['itens'] as Map<String, dynamic>? ?? {}).forEach(
        (k, v) => p.itens[k] = DesempenhoItem.deJson(v as Map<String, dynamic>));
    p.niveis.addAll((j['niveis'] as Map<String, dynamic>? ?? {}).cast<String, int>());
    (j['janelas'] as Map<String, dynamic>? ?? {})
        .forEach((k, v) => p.janelas[k] = (v as List).cast<bool>().toList());
    p.concluidas.addAll((j['concluidas'] as Map<String, dynamic>? ?? {}).cast<String, int>());
    p.coresOuvidas.addAll((j['coresOuvidas'] as List? ?? []).cast<String>());
    p.misturas.addAll((j['misturas'] as List? ?? []).cast<String>());
    return p;
  }
}
