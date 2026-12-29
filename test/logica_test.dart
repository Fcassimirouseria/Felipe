import 'dart:io';
import 'dart:math';

import 'package:capi_aprender/core/audio/falas.dart';
import 'package:capi_aprender/core/learning/aprendizagem.dart';
import 'package:capi_aprender/core/persistence/armazenamento_memoria.dart';
import 'package:capi_aprender/core/progress/progresso.dart';
import 'package:capi_aprender/core/progress/progresso_controller.dart';
import 'package:capi_aprender/core/rewards/recompensas.dart';
import 'package:capi_aprender/core/settings/configuracoes.dart';
import 'package:capi_aprender/features/adultos/porta_adultos.dart';
import 'package:capi_aprender/features/cores/cores.dart';
import 'package:capi_aprender/features/cores/rodada.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('mistura', () {
    test('as três misturas, em qualquer ordem', () {
      expect(misturar(CorApp.vermelho, CorApp.amarelo), CorApp.laranja);
      expect(misturar(CorApp.amarelo, CorApp.azul), CorApp.verde);
      expect(misturar(CorApp.azul, CorApp.vermelho), CorApp.roxo);
      expect(misturar(CorApp.azul, CorApp.azul), isNull);
    });
  });

  group('perguntas', () {
    for (final comObjetos in [false, true]) {
      test('a resposta certa está entre opções distintas (objetos: $comObjetos)', () {
        final gerador = GeradorPerguntas(comObjetos: comObjetos, sorteio: Random(1));
        for (var nivel = 1; nivel <= 3; nivel++) {
          String? anterior;
          for (var i = 0; i < 100; i++) {
            final p = gerador.criar(Progresso(), nivel);
            expect(p.opcoes, contains(p.correta));
            expect(p.opcoes.toSet().length, CorApp.opcoesDoNivel(nivel));
            expect(CorApp.doNivel(nivel), contains(p.correta));
            expect(p.item, isNot(anterior));
            anterior = p.item;
          }
        }
      });
    }
  });

  group('aprendizagem', () {
    test('sobe e desce de nível', () {
      final p = Progresso();
      for (var i = 0; i < 5; i++) {
        Aprendizagem.ajustarNivel(p, 'encontrar', dePrimeira: true);
      }
      expect(Aprendizagem.nivel(p, 'encontrar'), 2);
      for (var i = 0; i < 5; i++) {
        Aprendizagem.ajustarNivel(p, 'encontrar', dePrimeira: false);
      }
      expect(Aprendizagem.nivel(p, 'encontrar'), 1);
    });

    test('reforça o difícil e revisa pouco o dominado', () {
      final dificil = DesempenhoItem(recentes: [false, false, false]);
      final dominado = DesempenhoItem(recentes: [true, true, true]);
      expect(Aprendizagem.peso(dificil), greaterThan(Aprendizagem.peso(null)));
      expect(Aprendizagem.peso(dominado), lessThan(1));
    });
  });

  group('persistência', () {
    test('progresso e ajustes voltam depois de reabrir', () {
      final memoria = ArmazenamentoMemoria();
      ProgressoController(memoria)
        ..responder('encontrar', 'cor:azul', dePrimeira: false)
        ..ganharEstrelas(3)
        ..concluir('encontrar')
        ..ouviuCor('azul');
      ConfiguracoesController(memoria)
        ..narracao = false
        ..volume = .5;

      final p = ProgressoController(memoria).dados;
      expect(p.estrelas, 3);
      expect(p.itens['cor:azul']!.erros, 1);
      expect(p.concluidas['encontrar'], 1);
      expect(p.coresOuvidas, {'azul'});
      final c = ConfiguracoesController(memoria);
      expect(c.narracao, isFalse);
      expect(c.volume, .5);
    });

    test('dados corrompidos não travam o app; apagar zera', () async {
      final memoria = ArmazenamentoMemoria()..dados['progresso_v1'] = '{quebrado';
      final controle = ProgressoController(memoria);
      expect(controle.estrelas, 0);
      controle.ganharEstrelas(2);
      await controle.apagarTudo();
      expect(ProgressoController(memoria).estrelas, 0);
    });

    test('avisa quando ganha medalha', () {
      final controle = ProgressoController(ArmazenamentoMemoria());
      expect(controle.ganharEstrelas(9), isNull);
      expect(controle.ganharEstrelas(1), Medalha.bronze);
      expect(controle.ganharEstrelas(1), isNull);
    });
  });

  test('o desafio dos adultos é uma multiplicação por extenso', () {
    final d = Desafio(7, 8);
    expect(d.resposta, 56);
    expect(d.pergunta, 'Quanto é sete vezes oito?');
  });

  test('toda fala tem o seu arquivo MP3', () {
    for (final id in falas.keys) {
      expect(File('assets/audio/voz/$id.mp3').existsSync(), isTrue, reason: id);
    }
    for (final o in corDoObjeto.keys) {
      expect(falas, contains('pergunta_$o'));
      expect(falas, contains('resposta_$o'));
      expect(File('assets/imagens/objetos/$o.png').existsSync(), isTrue, reason: o);
    }
  });
}
