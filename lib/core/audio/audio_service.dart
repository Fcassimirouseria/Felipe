import 'package:flutter/foundation.dart';

enum Efeito { toque, acerto, tentar, pop, mistura, comemoracao, abertura }

/// Contrato de áudio usado pelas telas.
abstract class AudioService {
  /// Verdadeiro enquanto a Capi está falando (anima a boca).
  ValueListenable<bool> get falando;

  /// Fala as frases em sequência, interrompendo a fala anterior.
  Future<void> falar(List<String> ids);

  Future<void> efeito(Efeito e);

  Future<void> parar();
}
