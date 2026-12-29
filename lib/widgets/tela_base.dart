import 'package:flutter/material.dart';

import '../core/theme/tema.dart';
import 'botao_toque.dart';
import 'capi.dart';
import 'celebracao.dart';
import 'placar_estrelas.dart';

/// Moldura comum: botão de voltar, estrelas, Capi (toque para repetir a
/// instrução) e a área da brincadeira.
class TelaBase extends StatelessWidget {
  const TelaBase({
    super.key,
    required this.child,
    this.aoOuvirDeNovo,
    this.titulo = '',
    this.disparo = 0,
    this.feliz = false,
  });

  final Widget child;
  final VoidCallback? aoOuvirDeNovo;
  final String titulo;
  final int disparo;
  final bool feliz;

  @override
  Widget build(BuildContext context) {
    final baixa = MediaQuery.sizeOf(context).height < 500;
    return Scaffold(
      body: Celebracao(
        disparo: disparo,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Row(children: [
                SizedBox.square(
                  dimension: 64,
                  child: BotaoToque(
                    rotulo: 'Voltar',
                    circular: true,
                    margem: 6,
                    aoTocar: () => Navigator.of(context).maybePop(),
                    child: const FittedBox(child: Icon(Icons.arrow_back_rounded, color: Cores.traco)),
                  ),
                ),
                Expanded(
                  child: Text(titulo,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge),
                ),
                const PlacarEstrelas(),
              ]),
              if (aoOuvirDeNovo != null)
                SizedBox(
                  height: baixa ? 70 : 130,
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    AspectRatio(
                        aspectRatio: 1, child: Capi(feliz: feliz, aoTocar: aoOuvirDeNovo)),
                    const SizedBox(width: 16),
                    SizedBox.square(
                      dimension: 64,
                      child: BotaoToque(
                        rotulo: 'Ouvir de novo',
                        circular: true,
                        cor: Cores.sol,
                        margem: 6,
                        som: false,
                        aoTocar: aoOuvirDeNovo,
                        child: const FittedBox(
                            child: Icon(Icons.volume_up_rounded, color: Cores.traco)),
                      ),
                    ),
                  ]),
                ),
              const SizedBox(height: 12),
              Expanded(child: child),
            ]),
          ),
        ),
      ),
    );
  }
}
