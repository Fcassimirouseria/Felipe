import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../settings/configuracoes.dart';
import 'audio_service.dart';

/// Toca os MP3 embutidos no app. Um tocador para a voz e dois para efeitos.
/// Falhas de áudio são registradas e nunca travam a brincadeira.
class AudioPlayersService implements AudioService {
  AudioPlayersService(this._config) {
    _config.addListener(_aoMudarAjustes);
  }

  final ConfiguracoesController _config;
  final AudioPlayer _voz = AudioPlayer();
  final List<AudioPlayer> _efeitos = [AudioPlayer(), AudioPlayer()];
  int _proximo = 0;
  int _geracao = 0;
  Completer<void>? _fimDaFala;

  @override
  final ValueNotifier<bool> falando = ValueNotifier(false);

  Future<void> iniciar() async {
    try {
      // Permite que efeitos e voz toquem juntos, sem um calar o outro.
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
      );
    } catch (e) {
      debugPrint('Áudio: não foi possível configurar ($e)');
    }
    _voz.onPlayerComplete.listen((_) => _concluirFala());
  }

  void _concluirFala() {
    final c = _fimDaFala;
    if (c != null && !c.isCompleted) c.complete();
  }

  void _aoMudarAjustes() {
    if (!_config.narracao) parar();
    _voz.setVolume(_config.volume).catchError((Object e) => debugPrint('Áudio: $e'));
  }

  @override
  Future<void> falar(List<String> ids) async {
    await parar();
    if (!_config.narracao) return;
    final minha = _geracao;
    falando.value = true;
    for (final id in ids) {
      if (minha != _geracao) return;
      final fim = _fimDaFala = Completer<void>();
      try {
        await _voz.play(AssetSource('audio/voz/$id.mp3'), volume: _config.volume);
        await fim.future.timeout(const Duration(seconds: 8), onTimeout: () {});
      } catch (e) {
        debugPrint('Áudio: falha na fala $id ($e)');
      }
    }
    if (minha == _geracao) falando.value = false;
  }

  @override
  Future<void> efeito(Efeito e) async {
    if (!_config.efeitos) return;
    final tocador = _efeitos[_proximo++ % _efeitos.length];
    try {
      await tocador.stop();
      await tocador.play(AssetSource('audio/efeitos/${e.name}.mp3'), volume: _config.volume * .7);
    } catch (erro) {
      debugPrint('Áudio: falha no efeito ${e.name} ($erro)');
    }
  }

  @override
  Future<void> parar() async {
    _geracao++;
    _concluirFala();
    falando.value = false;
    try {
      await _voz.stop();
    } catch (e) {
      debugPrint('Áudio: $e');
    }
  }
}
