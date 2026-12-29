import 'dart:math';

import 'package:flutter/widgets.dart';

/// Grade de quadrados que escolhe o número de colunas para que os itens
/// fiquem o maior possível, sem rolagem, em celular ou tablet.
class GradeAdaptavel extends StatelessWidget {
  const GradeAdaptavel({super.key, required this.children, this.espaco = 14, this.maximo = 260});

  final List<Widget> children;
  final double espaco;
  final double maximo;

  /// (colunas, lado do quadrado)
  static (int, double) calcular(int total, Size area, double espaco) {
    var melhor = (1, 0.0);
    for (var colunas = 1; colunas <= total; colunas++) {
      final linhas = (total / colunas).ceil();
      final lado = min(
        (area.width - espaco * (colunas - 1)) / colunas,
        (area.height - espaco * (linhas - 1)) / linhas,
      );
      if (lado > melhor.$2) melhor = (colunas, lado);
    }
    return melhor;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final (colunas, ladoLivre) =
          calcular(children.length, Size(c.maxWidth, c.maxHeight), espaco);
      // O "floor" evita que arredondamentos joguem um item para a linha de baixo.
      final lado = max(0.0, min(ladoLivre, maximo).floorToDouble());
      return Center(
        child: SizedBox(
          width: colunas * lado + (colunas - 1) * espaco + .5,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: espaco,
            runSpacing: espaco,
            children: [for (final w in children) SizedBox.square(dimension: lado, child: w)],
          ),
        ),
      );
    });
  }
}
