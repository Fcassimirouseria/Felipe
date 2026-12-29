import 'package:flutter/widgets.dart';

/// Em pé: brincadeira em cima e controles embaixo.
/// Deitado: lado a lado, para nada ficar espremido.
class DuasAreas extends StatelessWidget {
  const DuasAreas({
    super.key,
    required this.principal,
    required this.controles,
    this.alturaControles,
  });

  final Widget principal;
  final Widget controles;

  /// Altura fixa dos controles quando em pé (sem valor: metade da área).
  final double? alturaControles;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth > c.maxHeight) {
        return Row(children: [
          Expanded(child: principal),
          const SizedBox(width: 16),
          Expanded(child: controles),
        ]);
      }
      return Column(children: [
        Expanded(child: principal),
        const SizedBox(height: 10),
        if (alturaControles == null)
          Expanded(child: controles)
        else
          SizedBox(height: alturaControles, child: controles),
      ]);
    });
  }
}
