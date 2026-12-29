import 'dart:ui';

/// As dez cores trabalhadas no módulo.
enum CorApp {
  vermelho(Color(0xFFE53935)),
  azul(Color(0xFF1E88E5)),
  amarelo(Color(0xFFFFD600)),
  verde(Color(0xFF43A047)),
  laranja(Color(0xFFFB8C00)),
  roxo(Color(0xFF8E24AA)),
  rosa(Color(0xFFF48FB1)),
  marrom(Color(0xFF6D4023)),
  preto(Color(0xFF263238)),
  branco(Color(0xFFFFFFFF));

  const CorApp(this.cor);
  final Color cor;

  static const primarias = [vermelho, azul, amarelo];

  /// Cores que entram em cada nível de dificuldade.
  static List<CorApp> doNivel(int nivel) => switch (nivel) {
        1 => primarias,
        2 => values.sublist(0, 6),
        _ => values,
      };

  static int opcoesDoNivel(int nivel) => switch (nivel) { 1 => 3, 2 => 4, _ => 6 };
}

/// Desenhos usados na associação de objetos às cores.
const Map<String, CorApp> corDoObjeto = {
  'maca': CorApp.vermelho,
  'morango': CorApp.vermelho,
  'banana': CorApp.amarelo,
  'sol': CorApp.amarelo,
  'folha': CorApp.verde,
  'sapo': CorApp.verde,
  'laranja': CorApp.laranja,
  'cenoura': CorApp.laranja,
  'uva': CorApp.roxo,
  'porquinho': CorApp.rosa,
  'brigadeiro': CorApp.marrom,
  'nuvem': CorApp.branco,
  'pneu': CorApp.preto,
  'baleia': CorApp.azul,
};

/// Mistura de tintas. Devolve null se não for um par de cores primárias.
CorApp? misturar(CorApp a, CorApp b) {
  final par = {a, b};
  if (par.length != 2) return null;
  if (par.containsAll([CorApp.vermelho, CorApp.amarelo])) return CorApp.laranja;
  if (par.containsAll([CorApp.azul, CorApp.amarelo])) return CorApp.verde;
  if (par.containsAll([CorApp.vermelho, CorApp.azul])) return CorApp.roxo;
  return null;
}
