import 'package:flutter/material.dart';

import 'app.dart';
import 'core/audio/audio_players_service.dart';
import 'core/persistence/armazenamento.dart';
import 'core/progress/progresso_controller.dart';
import 'core/settings/configuracoes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final armazenamento = await ArmazenamentoLocal.abrir();
  final configuracoes = ConfiguracoesController(armazenamento);
  final progresso = ProgressoController(armazenamento);
  final audio = AudioPlayersService(configuracoes);
  await audio.iniciar();
  runApp(CapiApp(configuracoes: configuracoes, progresso: progresso, audio: audio));
}
