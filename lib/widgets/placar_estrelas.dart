import 'package:flutter/material.dart';

import '../core/escopo.dart';
import '../core/theme/tema.dart';

class PlacarEstrelas extends StatelessWidget {
  const PlacarEstrelas({super.key});

  @override
  Widget build(BuildContext context) {
    final progresso = Escopo.de(context).progresso;
    return ListenableBuilder(
      listenable: progresso,
      builder: (context, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Cores.traco, width: 3),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.star_rounded, color: Cores.sol, size: 32),
          const SizedBox(width: 6),
          Text('${progresso.estrelas}', style: Theme.of(context).textTheme.titleLarge),
        ]),
      ),
    );
  }
}
