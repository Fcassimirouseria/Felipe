/// Os nove módulos do projeto. [disponivel] muda a cada etapa entregue.
enum Modulo {
  cores('Cores', disponivel: true),
  letras('Letras'),
  numeros('Números'),
  silabas('Sílabas'),
  formas('Formas'),
  memoria('Memória'),
  quebra('Quebra-cabeça'),
  animais('Animais'),
  desenho('Desenho');

  const Modulo(this.titulo, {this.disponivel = false});
  final String titulo;
  final bool disponivel;
}
