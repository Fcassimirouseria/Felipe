import 'dart:ui';

/// Região pintável, em coordenadas de 0 a 100.
sealed class Regiao {
  const Regiao();
  Path caminho();
}

class Oval extends Regiao {
  const Oval(this.cx, this.cy, this.rx, this.ry);
  final double cx, cy, rx, ry;

  @override
  Path caminho() =>
      Path()..addOval(Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2));
}

class Poligono extends Regiao {
  const Poligono(this.pontos);

  /// Lista x, y, x, y...
  final List<double> pontos;

  @override
  Path caminho() => Path()
    ..addPolygon(
        [for (var i = 0; i < pontos.length; i += 2) Offset(pontos[i], pontos[i + 1])], true);
}

class Desenho {
  const Desenho(this.nome, this.regioes);
  final String nome;

  /// Da camada de trás para a da frente.
  final List<Regiao> regioes;
}

const desenhos = [
  Desenho('casa', [
    Poligono([0, 80, 100, 80, 100, 100, 0, 100]), // grama
    Oval(83, 15, 11, 11), // sol
    Poligono([68, 28, 77, 28, 77, 48, 68, 48]), // chaminé
    Poligono([20, 50, 80, 50, 80, 88, 20, 88]), // parede
    Poligono([10, 52, 50, 16, 90, 52]), // telhado
    Poligono([43, 62, 59, 62, 59, 88, 43, 88]), // porta
    Poligono([25, 60, 38, 60, 38, 73, 25, 73]), // janela
    Poligono([63, 60, 76, 60, 76, 73, 63, 73]), // janela
  ]),
  Desenho('borboleta', [
    Oval(27, 34, 23, 22),
    Oval(73, 34, 23, 22),
    Oval(31, 68, 19, 18),
    Oval(69, 68, 19, 18),
    Oval(24, 33, 9, 9),
    Oval(76, 33, 9, 9),
    Oval(50, 54, 7, 30), // corpo
    Oval(50, 20, 10, 10), // cabeça
  ]),
  Desenho('peixe', [
    Poligono([66, 50, 95, 26, 88, 50, 95, 74]), // cauda
    Poligono([30, 31, 52, 12, 62, 33]), // nadadeira de cima
    Poligono([34, 69, 56, 86, 60, 66]), // nadadeira de baixo
    Oval(43, 50, 35, 23), // corpo
    Oval(22, 44, 6, 6), // olho
    Oval(47, 52, 7, 12),
    Oval(62, 50, 5, 9),
    Oval(9, 20, 5, 5), // bolhas
    Oval(16, 8, 4, 4),
  ]),
];
