import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../persistence/armazenamento.dart';

/// Ajustes feitos pelos adultos.
class ConfiguracoesController extends ChangeNotifier {
  ConfiguracoesController(this._armazenamento) {
    final texto = _armazenamento.ler(_chave);
    if (texto == null) return;
    try {
      final j = jsonDecode(texto) as Map<String, dynamic>;
      _efeitos = j['efeitos'] as bool? ?? true;
      _narracao = j['narracao'] as bool? ?? true;
      _liberarTudo = j['liberarTudo'] as bool? ?? false;
      _volume = ((j['volume'] as num?)?.toDouble() ?? 1).clamp(0.0, 1.0);
    } catch (e) {
      debugPrint('Ajustes inválidos, usando o padrão: $e');
    }
  }

  static const _chave = 'ajustes';
  final Armazenamento _armazenamento;

  bool _efeitos = true;
  bool _narracao = true;
  bool _liberarTudo = false;
  double _volume = 1;

  bool get efeitos => _efeitos;
  bool get narracao => _narracao;
  bool get liberarTudo => _liberarTudo;
  double get volume => _volume;

  set efeitos(bool v) => _mudar(() => _efeitos = v);
  set narracao(bool v) => _mudar(() => _narracao = v);
  set liberarTudo(bool v) => _mudar(() => _liberarTudo = v);
  set volume(double v) => _mudar(() => _volume = v.clamp(0.0, 1.0));

  void _mudar(VoidCallback f) {
    f();
    notifyListeners();
    _armazenamento.gravar(
      _chave,
      jsonEncode({
        'efeitos': _efeitos,
        'narracao': _narracao,
        'liberarTudo': _liberarTudo,
        'volume': _volume,
      }),
    );
  }
}
