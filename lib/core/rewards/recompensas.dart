import '../progress/progresso.dart';

enum Medalha {
  bronze('Medalha de bronze', 10),
  prata('Medalha de prata', 30),
  ouro('Medalha de ouro', 60);

  const Medalha(this.titulo, this.estrelas);
  final String titulo;
  final int estrelas;
}

class Conquista {
  const Conquista(this.id, this.titulo, this.alcancada);
  final String id;
  final String titulo;
  final bool Function(Progresso) alcancada;
}

final List<Conquista> conquistas = [
  Conquista('primeira', 'Primeira estrela', (p) => p.estrelas >= 1),
  Conquista('cores', 'Conheceu todas as cores', (p) => p.coresOuvidas.length >= 10),
  Conquista('misturas', 'Mestre das misturas', (p) => p.misturas.length >= 3),
  Conquista('pintor', 'Primeira pintura', (p) => (p.concluidas['pintura'] ?? 0) >= 1),
  Conquista('baloes', 'Estourou os balões', (p) => (p.concluidas['baloes'] ?? 0) >= 1),
  Conquista('persistente', 'Brincou 10 vezes',
      (p) => p.concluidas.values.fold(0, (a, b) => a + b) >= 10),
];

List<Medalha> medalhasDe(Progresso p) =>
    Medalha.values.where((m) => p.estrelas >= m.estrelas).toList();
