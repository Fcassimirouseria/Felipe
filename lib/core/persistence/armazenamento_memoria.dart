import 'armazenamento.dart';

/// Usado nos testes automatizados.
class ArmazenamentoMemoria implements Armazenamento {
  final Map<String, String> dados = {};

  @override
  String? ler(String chave) => dados[chave];

  @override
  Future<void> gravar(String chave, String valor) async => dados[chave] = valor;

  @override
  Future<void> apagar(String chave) async => dados.remove(chave);
}
