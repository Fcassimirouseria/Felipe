import 'package:flutter/material.dart';

import 'tela_baloes.dart';
import 'tela_conhecer.dart';
import 'tela_escolha.dart';
import 'tela_mistura.dart';
import 'tela_pintura.dart';

/// Brincadeiras do módulo, na ordem em que são liberadas.
enum AtividadeCores {
  conhecer('Conhecer', Icons.hearing_rounded, 0),
  encontrar('Encontrar', Icons.search_rounded, 0),
  pintura('Pintar', Icons.brush_rounded, 0),
  objetos('Coisas', Icons.category_rounded, 3),
  baloes('Balões', Icons.celebration_rounded, 8),
  mistura('Misturar', Icons.science_rounded, 14);

  const AtividadeCores(this.titulo, this.icone, this.estrelasNecessarias);
  final String titulo;
  final IconData icone;
  final int estrelasNecessarias;

  bool liberada(int estrelas, {bool tudo = false}) => tudo || estrelas >= estrelasNecessarias;

  Widget construir() => switch (this) {
        conhecer => const TelaConhecer(),
        encontrar => const TelaEscolha(comObjetos: false),
        pintura => const TelaPintura(),
        objetos => const TelaEscolha(comObjetos: true),
        baloes => const TelaBaloes(),
        mistura => const TelaMistura(),
      };
}
