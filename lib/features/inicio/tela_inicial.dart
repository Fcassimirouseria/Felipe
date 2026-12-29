import 'package:flutter/material.dart';

import '../../core/audio/audio_service.dart';
import '../../core/escopo.dart';
import '../../core/navigation/rotas.dart';
import '../../core/theme/tema.dart';
import '../../widgets/botao_toque.dart';
import '../../widgets/capi.dart';
import '../../widgets/grade_adaptavel.dart';
import '../../widgets/placar_estrelas.dart';
import '../adultos/porta_adultos.dart';
import '../cores/atividades.dart';
import 'modulos.dart';

class TelaInicial extends StatefulWidget {
  const TelaInicial({super.key});

  @override
  State<TelaInicial> createState() => _TelaInicialState();
}

class _TelaInicialState extends State<TelaInicial> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final audio = Escopo.de(context).audio;
      audio.efeito(Efeito.abertura);
      audio.falar(['ola']);
    });
  }

  /// Leva para a brincadeira liberada que a criança fez menos vezes.
  void _comecar() {
    final escopo = Escopo.de(context);
    final dados = escopo.progresso.dados;
    final proxima = AtividadeCores.values
        .where((a) => a.liberada(dados.estrelas, tudo: escopo.configuracoes.liberarTudo))
        .reduce((a, b) =>
            (dados.concluidas[b.name] ?? 0) < (dados.concluidas[a.name] ?? 0) ? b : a);
    Navigator.pushNamed(context, Rotas.atividade(proxima));
  }

  void _abrir(Modulo m) {
    final audio = Escopo.de(context).audio;
    if (!m.disponivel) {
      audio.falar([m == Modulo.letras ? 'letras_em_breve' : 'em_breve']);
      return;
    }
    audio.falar(['vamos_cores']);
    Navigator.pushNamed(context, Rotas.cores);
  }

  Future<void> _abrirAdultos() async {
    final audio = Escopo.de(context).audio;
    await audio.parar();
    if (!mounted) return;
    final passou = await pedirAutorizacaoAdulto(context);
    if (passou && mounted) await Navigator.pushNamed(context, Rotas.adultos);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Cores.ceu, Cores.creme, Cores.grama],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: LayoutBuilder(builder: (context, c) {
              final deitado = c.maxWidth > c.maxHeight;
              final grade = GradeAdaptavel(
                maximo: 180,
                children: [for (final m in Modulo.values) _botaoModulo(m)],
              );
              final apresentacao = _apresentacao(context);
              return Column(children: [
                _topo(),
                const SizedBox(height: 8),
                Expanded(
                  child: deitado
                      ? Row(children: [
                          Expanded(flex: 2, child: apresentacao),
                          const SizedBox(width: 16),
                          Expanded(flex: 3, child: grade),
                        ])
                      : Column(children: [
                          Expanded(flex: 2, child: apresentacao),
                          const SizedBox(height: 12),
                          Expanded(flex: 3, child: grade),
                        ]),
                ),
              ]);
            }),
          ),
        ),
      ),
    );
  }

  Widget _topo() => Row(children: [
        SizedBox.square(
          dimension: 60,
          child: BotaoToque(
            rotulo: 'Área dos adultos',
            circular: true,
            margem: 6,
            aoTocar: _abrirAdultos,
            child: const FittedBox(child: Icon(Icons.settings_rounded, color: Cores.traco)),
          ),
        ),
        const Spacer(),
        const PlacarEstrelas(),
        const SizedBox(width: 10),
        SizedBox.square(
          dimension: 60,
          child: BotaoToque(
            rotulo: 'Minhas conquistas',
            circular: true,
            cor: Cores.sol,
            margem: 6,
            aoTocar: () => Navigator.pushNamed(context, Rotas.conquistas),
            child: const FittedBox(child: Icon(Icons.emoji_events_rounded, color: Cores.traco)),
          ),
        ),
      ]);

  Widget _apresentacao(BuildContext context) => Column(children: [
        Expanded(child: Capi(aoTocar: () => Escopo.de(context).audio.falar(['ola']))),
        const SizedBox(height: 8),
        SizedBox(
          width: 180,
          height: 76,
          child: BotaoToque(
            rotulo: 'Começar',
            cor: Cores.coral,
            aoTocar: _comecar,
            child: const FittedBox(child: Icon(Icons.play_arrow_rounded, color: Colors.white)),
          ),
        ),
        const SizedBox(height: 6),
      ]);

  Widget _botaoModulo(Modulo m) => BotaoToque(
        key: ValueKey('modulo_${m.name}'),
        rotulo: m.disponivel ? m.titulo : '${m.titulo}, em breve',
        cor: m.disponivel ? Colors.white : const Color(0xFFE4E4E4),
        margem: 6,
        aoTocar: () => _abrir(m),
        child: Column(children: [
          Expanded(
            child: Stack(fit: StackFit.expand, children: [
              Opacity(
                opacity: m.disponivel ? 1 : .35,
                child: Image.asset('assets/imagens/modulos/${m.name}.png'),
              ),
              if (!m.disponivel)
                const Align(
                  alignment: Alignment.bottomRight,
                  child: Icon(Icons.construction_rounded, color: Cores.traco, size: 22),
                ),
            ]),
          ),
          SizedBox(
            height: 16,
            child: FittedBox(
                child: Text(m.titulo,
                    style: const TextStyle(fontWeight: FontWeight.w800, color: Cores.traco))),
          ),
        ]),
      );
}
