import 'package:flutter/material.dart';

import 'core/audio/audio_service.dart';
import 'core/escopo.dart';
import 'core/navigation/rotas.dart';
import 'core/progress/progresso_controller.dart';
import 'core/settings/configuracoes.dart';
import 'core/theme/tema.dart';

class CapiApp extends StatefulWidget {
  const CapiApp({
    super.key,
    required this.configuracoes,
    required this.progresso,
    required this.audio,
  });

  final ConfiguracoesController configuracoes;
  final ProgressoController progresso;
  final AudioService audio;

  @override
  State<CapiApp> createState() => _CapiAppState();
}

class _CapiAppState extends State<CapiApp> {
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    // Silencia o app quando ele sai da tela.
    _ciclo = AppLifecycleListener(onPause: widget.audio.parar, onHide: widget.audio.parar);
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Escopo(
      configuracoes: widget.configuracoes,
      progresso: widget.progresso,
      audio: widget.audio,
      child: MaterialApp(
        title: 'Capi',
        debugShowCheckedModeBanner: false,
        theme: criarTema(),
        onGenerateRoute: Rotas.gerar,
      ),
    );
  }
}
