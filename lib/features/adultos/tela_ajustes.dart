import 'package:flutter/material.dart';

import '../../core/escopo.dart';

const textoPrivacidade =
    'Este aplicativo funciona sem internet, não pede cadastro, não mostra anúncios, '
    'não vende nada e não coleta nem envia dados. As estrelas, o desempenho nas '
    'brincadeiras e os ajustes ficam guardados somente neste aparelho e podem ser '
    'apagados no botão abaixo ou ao desinstalar o aplicativo.';

/// Ajustes dos adultos. Os relatórios completos chegam na Etapa 10.
class TelaAjustes extends StatelessWidget {
  const TelaAjustes({super.key});

  Future<void> _apagar(BuildContext context) async {
    final progresso = Escopo.de(context).progresso;
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Apagar o progresso?'),
        content: const Text('Todas as estrelas e conquistas serão perdidas.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Apagar')),
        ],
      ),
    );
    if (confirmou ?? false) await progresso.apagarTudo();
  }

  @override
  Widget build(BuildContext context) {
    final escopo = Escopo.de(context);
    final config = escopo.configuracoes;
    return Scaffold(
      appBar: AppBar(title: const Text('Área dos adultos')),
      body: ListenableBuilder(
        listenable: Listenable.merge([config, escopo.progresso]),
        builder: (context, _) => ListView(padding: const EdgeInsets.all(12), children: [
          Card(
            child: Column(children: [
              SwitchListTile(
                title: const Text('Narração'),
                value: config.narracao,
                onChanged: (v) => config.narracao = v,
              ),
              SwitchListTile(
                title: const Text('Efeitos sonoros'),
                value: config.efeitos,
                onChanged: (v) => config.efeitos = v,
              ),
              ListTile(
                title: const Text('Volume'),
                subtitle: Slider(value: config.volume, onChanged: (v) => config.volume = v),
              ),
              SwitchListTile(
                title: const Text('Liberar todas as brincadeiras'),
                value: config.liberarTudo,
                onChanged: (v) => config.liberarTudo = v,
              ),
            ]),
          ),
          Card(
            child: ListTile(
              title: const Text('Progresso'),
              subtitle: Text('${escopo.progresso.estrelas} estrelas'),
              trailing: OutlinedButton(
                  onPressed: () => _apagar(context), child: const Text('Apagar dados')),
            ),
          ),
          const Card(
            child: ListTile(title: Text('Privacidade'), subtitle: Text(textoPrivacidade)),
          ),
        ]),
      ),
    );
  }
}
