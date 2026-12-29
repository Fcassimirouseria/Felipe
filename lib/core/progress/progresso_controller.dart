import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../learning/aprendizagem.dart';
import '../persistence/armazenamento.dart';
import '../rewards/recompensas.dart';
import 'progresso.dart';

/// Único ponto de escrita do progresso: altera, salva e avisa as telas.
class ProgressoController extends ChangeNotifier {
  ProgressoController(this._armazenamento) {
    final texto = _armazenamento.ler(_chave);
    if (texto == null) return;
    try {
      _dados = Progresso.deJson(jsonDecode(texto) as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Progresso corrompido, começando de novo: $e');
    }
  }

  static const _chave = 'progresso_v1';
  final Armazenamento _armazenamento;
  Progresso _dados = Progresso();

  Progresso get dados => _dados;
  int get estrelas => _dados.estrelas;

  /// Registra uma resposta. Só o primeiro toque conta para a adaptação.
  void responder(String atividade, String item, {required bool dePrimeira}) {
    Aprendizagem.registrar(_dados, item, dePrimeira: dePrimeira);
    Aprendizagem.ajustarNivel(_dados, atividade, dePrimeira: dePrimeira);
    _salvar();
  }

  /// Soma estrelas e devolve a medalha nova, se houver.
  Medalha? ganharEstrelas(int quantidade) {
    final antes = medalhasDe(_dados).length;
    _dados.estrelas += quantidade;
    _salvar();
    final depois = medalhasDe(_dados);
    return depois.length > antes ? depois.last : null;
  }

  void concluir(String atividade) {
    _dados.concluidas.update(atividade, (v) => v + 1, ifAbsent: () => 1);
    _salvar();
  }

  void ouviuCor(String cor) {
    if (_dados.coresOuvidas.add(cor)) _salvar();
  }

  void descobriuMistura(String cor) {
    if (_dados.misturas.add(cor)) _salvar();
  }

  Future<void> apagarTudo() async {
    _dados = Progresso();
    await _armazenamento.apagar(_chave);
    notifyListeners();
  }

  void _salvar() {
    notifyListeners();
    _armazenamento.gravar(_chave, jsonEncode(_dados.paraJson()));
  }
}
