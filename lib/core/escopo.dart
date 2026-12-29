import 'package:flutter/widgets.dart';

import 'audio/audio_service.dart';
import 'progress/progresso_controller.dart';
import 'settings/configuracoes.dart';

/// Entrega os serviços do app para qualquer tela, sem pacotes extras.
class Escopo extends InheritedWidget {
  const Escopo({
    super.key,
    required this.configuracoes,
    required this.progresso,
    required this.audio,
    required super.child,
  });

  final ConfiguracoesController configuracoes;
  final ProgressoController progresso;
  final AudioService audio;

  static Escopo de(BuildContext context) =>
      context.getInheritedWidgetOfExactType<Escopo>()!;

  @override
  bool updateShouldNotify(Escopo oldWidget) => false;
}
