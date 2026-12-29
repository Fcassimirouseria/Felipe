import 'package:capi_aprender/app.dart';
import 'package:capi_aprender/core/audio/audio_silencioso.dart';
import 'package:capi_aprender/core/persistence/armazenamento_memoria.dart';
import 'package:capi_aprender/core/progress/progresso_controller.dart';
import 'package:capi_aprender/core/settings/configuracoes.dart';
import 'package:capi_aprender/features/cores/atividades.dart';
import 'package:capi_aprender/features/cores/cores.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

late AudioSilencioso audio;
late ProgressoController progresso;

Future<void> abrir(WidgetTester tester, {Size tela = const Size(400, 800)}) async {
  tester.view.physicalSize = tela;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  final memoria = ArmazenamentoMemoria();
  final config = ConfiguracoesController(memoria)..liberarTudo = true;
  audio = AudioSilencioso();
  progresso = ProgressoController(memoria);
  await tester.pumpWidget(CapiApp(configuracoes: config, progresso: progresso, audio: audio));
  await passar(tester);
}

/// Avança o relógio do teste o bastante para transições e esperas curtas.
Future<void> passar(WidgetTester tester, [int segundos = 2]) async {
  for (var i = 0; i < segundos * 4; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

Future<void> tocar(WidgetTester tester, String chave) async {
  await tester.tap(find.byKey(ValueKey(chave)));
  await passar(tester, 1);
}

Future<void> irPara(WidgetTester tester, AtividadeCores a) async {
  await tocar(tester, 'modulo_cores');
  await tocar(tester, 'atividade_${a.name}');
}

void main() {
  const telas = {
    'celular pequeno': Size(360, 640),
    'celular deitado': Size(640, 360),
    'tablet': Size(800, 1280),
    'tablet deitado': Size(1280, 800),
  };

  for (final tela in telas.entries) {
    testWidgets('todas as telas abrem sem estouro: ${tela.key}', (tester) async {
      await abrir(tester, tela: tela.value);
      expect(tester.takeException(), isNull);
      await tocar(tester, 'modulo_cores');
      for (final a in AtividadeCores.values) {
        await tocar(tester, 'atividade_${a.name}');
        expect(tester.takeException(), isNull, reason: a.name);
        await tester.tap(find.bySemanticsLabel('Voltar').last);
        await passar(tester, 1);
      }
    });
  }

  testWidgets('encontrar a cor: erro orienta, acerto registra', (tester) async {
    await abrir(tester);
    await irPara(tester, AtividadeCores.encontrar);
    final pedida = CorApp.values.byName(
        audio.falasPedidas.lastWhere((f) => f.startsWith('encontre_')).substring(9));
    final errada = CorApp.primarias.firstWhere((c) => c != pedida);

    await tocar(tester, 'opcao_${errada.name}');
    expect(audio.falasPedidas, contains('essa_${errada.name}'));
    expect(progresso.estrelas, 0);

    await tocar(tester, 'opcao_${pedida.name}');
    await passar(tester);
    expect(progresso.dados.itens['cor:${pedida.name}']!.erros, 1);
  });

  testWidgets('conhecer todas as cores dá estrelas', (tester) async {
    await abrir(tester);
    await irPara(tester, AtividadeCores.conhecer);
    for (final c in CorApp.values) {
      await tocar(tester, 'cor_${c.name}');
    }
    expect(progresso.estrelas, 2);
    expect(progresso.dados.concluidas['conhecer'], 1);
  });

  testWidgets('balões: estourar os certos registra o acerto', (tester) async {
    await abrir(tester);
    await irPara(tester, AtividadeCores.baloes);
    final alvo = audio.falasPedidas.lastWhere((f) => f.startsWith('baloes_')).substring(7);
    final certos = find.byWidgetPredicate((w) {
      final k = w.key;
      return k is ValueKey<String> && k.value.startsWith('balao_') && k.value.endsWith(alvo);
    });
    final total = certos.evaluate().length;
    expect(total, 3);
    for (var i = 0; i < total; i++) {
      await tester.tap(certos.at(i));
      await tester.pump(const Duration(milliseconds: 200));
    }
    await passar(tester, 3);
    expect(progresso.estrelas, 1);
  });

  testWidgets('mistura: descobre as três cores', (tester) async {
    await abrir(tester);
    await irPara(tester, AtividadeCores.mistura);
    for (final par in [
      ['vermelho', 'amarelo'],
      ['azul', 'amarelo'],
      ['vermelho', 'azul'],
    ]) {
      await tocar(tester, 'pote_${par[0]}');
      await tocar(tester, 'pote_${par[1]}');
      await passar(tester);
    }
    expect(progresso.dados.misturas, {'laranja', 'verde', 'roxo'});
    expect(audio.falasPedidas, contains('mistura_todas'));
  });

  testWidgets('mistura: um pote já usado pode começar a próxima', (tester) async {
    await abrir(tester);
    await irPara(tester, AtividadeCores.mistura);
    await tocar(tester, 'pote_vermelho');
    await tocar(tester, 'pote_amarelo');
    await passar(tester);
    await tocar(tester, 'pote_amarelo');
    await tocar(tester, 'pote_azul');
    await passar(tester);
    expect(progresso.dados.misturas, {'laranja', 'verde'});
  });

  testWidgets('área dos adultos pede a conta', (tester) async {
    await abrir(tester);
    await tester.tap(find.bySemanticsLabel('Área dos adultos'));
    await passar(tester, 1);
    expect(find.text('Somente para adultos'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await passar(tester, 1);
    expect(find.text('Narração'), findsNothing);
  });
}
