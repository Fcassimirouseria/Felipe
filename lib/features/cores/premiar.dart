import '../../core/audio/audio_service.dart';
import '../../core/escopo.dart';

/// Encerra uma brincadeira: registra, dá estrelas e comemora.
Future<void> concluirBrincadeira(
  Escopo escopo,
  String atividade, {
  required int estrelas,
  String fala = 'rodada_fim',
}) {
  escopo.progresso.concluir(atividade);
  final medalha = escopo.progresso.ganharEstrelas(estrelas);
  escopo.audio.efeito(Efeito.comemoracao);
  return escopo.audio.falar([fala, if (medalha != null) 'medalha']);
}
