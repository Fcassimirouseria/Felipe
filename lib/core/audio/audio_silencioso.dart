import 'package:flutter/foundation.dart';

import 'audio_service.dart';

/// Não toca nada: apenas registra o que foi pedido (testes automatizados).
class AudioSilencioso implements AudioService {
  final List<String> falasPedidas = [];
  final List<Efeito> efeitosPedidos = [];

  @override
  final ValueNotifier<bool> falando = ValueNotifier(false);

  @override
  Future<void> falar(List<String> ids) async => falasPedidas.addAll(ids);

  @override
  Future<void> efeito(Efeito e) async => efeitosPedidos.add(e);

  @override
  Future<void> parar() async {}
}
