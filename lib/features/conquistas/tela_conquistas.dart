import 'package:flutter/material.dart';

import '../../core/escopo.dart';
import '../../core/rewards/recompensas.dart';
import '../../core/theme/tema.dart';
import '../../widgets/tela_base.dart';

class TelaConquistas extends StatefulWidget {
  const TelaConquistas({super.key});

  @override
  State<TelaConquistas> createState() => _TelaConquistasState();
}

class _TelaConquistasState extends State<TelaConquistas> {
  void _falar() => Escopo.de(context).audio.falar(['conquistas']);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _falar();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dados = Escopo.de(context).progresso.dados;
    final medalhas = medalhasDe(dados);
    const coresMedalha = [Color(0xFFCD7F32), Color(0xFFB0BEC5), Color(0xFFFFC107)];
    return TelaBase(
      titulo: 'Conquistas',
      aoOuvirDeNovo: _falar,
      child: ListView(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          for (final m in Medalha.values)
            Semantics(
              label: '${m.titulo}${medalhas.contains(m) ? '' : ', ainda não conquistada'}',
              child: Column(children: [
                Icon(Icons.military_tech_rounded,
                    size: 90,
                    color: medalhas.contains(m) ? coresMedalha[m.index] : Colors.black12),
                Text('★ ${m.estrelas}', style: Theme.of(context).textTheme.titleMedium),
              ]),
            ),
        ]),
        const SizedBox(height: 12),
        for (final c in conquistas)
          Card(
            color: c.alcancada(dados) ? Colors.white : Colors.white54,
            child: ListTile(
              leading: Icon(
                c.alcancada(dados) ? Icons.star_rounded : Icons.star_outline_rounded,
                color: c.alcancada(dados) ? Cores.sol : Colors.black26,
                size: 44,
              ),
              title: Text(c.titulo, style: Theme.of(context).textTheme.titleMedium),
            ),
          ),
      ]),
    );
  }
}
