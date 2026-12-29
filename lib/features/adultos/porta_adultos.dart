import 'dart:math';

import 'package:flutter/material.dart';

const _porExtenso = ['três', 'quatro', 'cinco', 'seis', 'sete', 'oito', 'nove'];

/// Conta escrita por extenso: exige saber ler e multiplicar.
class Desafio {
  Desafio(this.a, this.b);
  factory Desafio.sortear(Random r) => Desafio(3 + r.nextInt(7), 3 + r.nextInt(7));

  final int a;
  final int b;
  int get resposta => a * b;
  String get pergunta => 'Quanto é ${_porExtenso[a - 3]} vezes ${_porExtenso[b - 3]}?';
}

Future<bool> pedirAutorizacaoAdulto(BuildContext context) async =>
    await showDialog<bool>(context: context, builder: (_) => const _PortaAdultos()) ?? false;

class _PortaAdultos extends StatefulWidget {
  const _PortaAdultos();

  @override
  State<_PortaAdultos> createState() => _PortaAdultosState();
}

class _PortaAdultosState extends State<_PortaAdultos> {
  final _sorteio = Random();
  late Desafio _desafio = Desafio.sortear(_sorteio);
  String _digitado = '';
  int _erros = 0;

  void _digitar(int n) {
    setState(() => _digitado += '$n');
    if (_digitado.length < '${_desafio.resposta}'.length) return;
    if (int.parse(_digitado) == _desafio.resposta) {
      Navigator.pop(context, true);
    } else if (++_erros >= 3) {
      Navigator.pop(context, false); // fecha após três erros
    } else {
      setState(() {
        _desafio = Desafio.sortear(_sorteio);
        _digitado = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Somente para adultos'),
      scrollable: true,
      content: SizedBox(
        width: 280,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_desafio.pergunta, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(_digitado.isEmpty ? '—' : _digitado,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
            for (var n = 0; n <= 9; n++)
              SizedBox(
                width: 64,
                height: 48,
                child: FilledButton.tonal(onPressed: () => _digitar(n), child: Text('$n')),
              ),
          ]),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
      ],
    );
  }
}
