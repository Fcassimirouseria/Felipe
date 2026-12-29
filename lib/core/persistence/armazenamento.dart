import 'package:shared_preferences/shared_preferences.dart';

/// Guarda textos no aparelho. A interface permite testar sem o Android.
abstract class Armazenamento {
  String? ler(String chave);
  Future<void> gravar(String chave, String valor);
  Future<void> apagar(String chave);
}

class ArmazenamentoLocal implements Armazenamento {
  ArmazenamentoLocal._(this._prefs);
  final SharedPreferences _prefs;

  static Future<ArmazenamentoLocal> abrir() async =>
      ArmazenamentoLocal._(await SharedPreferences.getInstance());

  @override
  String? ler(String chave) => _prefs.getString(chave);

  @override
  Future<void> gravar(String chave, String valor) async => _prefs.setString(chave, valor);

  @override
  Future<void> apagar(String chave) async => _prefs.remove(chave);
}
