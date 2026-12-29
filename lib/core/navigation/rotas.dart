import 'package:flutter/material.dart';

import '../../features/adultos/tela_ajustes.dart';
import '../../features/conquistas/tela_conquistas.dart';
import '../../features/cores/atividades.dart';
import '../../features/cores/tela_menu_cores.dart';
import '../../features/inicio/tela_inicial.dart';

abstract final class Rotas {
  static const inicio = '/';
  static const cores = '/cores';
  static const conquistas = '/conquistas';
  static const adultos = '/adultos';

  static String atividade(AtividadeCores a) => '$cores/${a.name}';

  static Route<void> gerar(RouteSettings s) {
    final nome = s.name ?? inicio;
    Widget tela = const TelaInicial();
    if (nome == cores) tela = const TelaMenuCores();
    if (nome == conquistas) tela = const TelaConquistas();
    if (nome == adultos) tela = const TelaAjustes();
    for (final a in AtividadeCores.values) {
      if (nome == atividade(a)) tela = a.construir();
    }
    return MaterialPageRoute<void>(settings: s, builder: (_) => tela);
  }
}
