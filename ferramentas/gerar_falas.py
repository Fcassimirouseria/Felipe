#!/usr/bin/env python3
"""Fonte única das falas do app. Gera os MP3 e lib/core/audio/falas.dart.

Uso (na raiz do projeto):
  python ferramentas/gerar_falas.py --modelo caminho/pt_BR-faber-medium.onnx
Sem --modelo, só regenera o arquivo Dart.
Requer: pip install piper-tts  e  ffmpeg no PATH.

Para trocar a voz por gravação humana, basta substituir os MP3 em
assets/audio/voz mantendo os mesmos nomes.
"""
import argparse, json, subprocess, tempfile, wave
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent

# id: (masculino, feminino, plural masculino)  — "a cor vermelha", "balões vermelhos"
CORES = {
    'vermelho': ('Vermelho', 'vermelha', 'vermelhos'),
    'azul': ('Azul', 'azul', 'azuis'),
    'amarelo': ('Amarelo', 'amarela', 'amarelos'),
    'verde': ('Verde', 'verde', 'verdes'),
    'laranja': ('Laranja', 'laranja', 'laranja'),
    'roxo': ('Roxo', 'roxa', 'roxos'),
    'rosa': ('Rosa', 'rosa', 'cor de rosa'),
    'marrom': ('Marrom', 'marrom', 'marrons'),
    'preto': ('Preto', 'preta', 'pretos'),
    'branco': ('Branco', 'branca', 'brancos'),
}
# id: (pergunta, resposta)
OBJETOS = {
    'maca': ('Qual é a cor da maçã?', 'A maçã é vermelha.'),
    'morango': ('Qual é a cor do morango?', 'O morango é vermelho.'),
    'banana': ('Qual é a cor da banana?', 'A banana é amarela.'),
    'sol': ('Qual é a cor do sol?', 'No nosso desenho, o sol é amarelo.'),
    'folha': ('Qual é a cor da folha?', 'A folha é verde.'),
    'sapo': ('Qual é a cor do sapo?', 'O sapo é verde.'),
    'laranja': ('Qual é a cor desta fruta?', 'A laranja é da cor laranja.'),
    'cenoura': ('Qual é a cor da cenoura?', 'A cenoura é laranja.'),
    'uva': ('Qual é a cor da uva?', 'Esta uva é roxa.'),
    'porquinho': ('Qual é a cor do porquinho?', 'O porquinho é rosa.'),
    'brigadeiro': ('Qual é a cor do brigadeiro?', 'O brigadeiro é marrom.'),
    'nuvem': ('Qual é a cor da nuvem?', 'A nuvem é branca.'),
    'pneu': ('Qual é a cor do pneu?', 'O pneu é preto.'),
    'baleia': ('Qual é a cor da baleia?', 'Esta baleia é azul.'),
}

FALAS = {
    'ola': 'Oi! Eu sou a Capi. Vamos brincar?',
    'vamos_cores': 'Vamos aprender as cores?',
    'letras_em_breve': 'A brincadeira com as letras está chegando!',
    'em_breve': 'Essa brincadeira está chegando!',
    'escolha': 'Escolha uma brincadeira.',
    'bloqueado': 'Junte mais estrelas para abrir esta brincadeira!',
    'conhecer': 'Toque nas cores para ouvir o nome de cada uma.',
    'conhecer_fim': 'Você conheceu todas as cores!',
    'objetos_intro': 'Vamos descobrir a cor das coisas!',
    'pintura_intro': 'Escolha uma cor e toque no desenho para pintar.',
    'pintura_fim': 'Que pintura linda!',
    'mistura_intro': 'Vamos misturar tintas? Toque em duas cores.',
    'mistura_outra': 'Escolha mais uma cor.',
    'mistura_todas': 'Você descobriu todas as misturas!',
    'mix_laranja': 'Vermelho com amarelo vira laranja!',
    'mix_verde': 'Azul com amarelo vira verde!',
    'mix_roxo': 'Vermelho com azul vira roxo!',
    'faca_laranja': 'Agora faça a cor laranja.',
    'faca_verde': 'Agora faça a cor verde.',
    'faca_roxo': 'Agora faça a cor roxa.',
    'elogio_1': 'Muito bem! Você conseguiu!',
    'elogio_2': 'Isso mesmo!',
    'elogio_3': 'Que legal! Você acertou!',
    'elogio_4': 'Parabéns!',
    'elogio_5': 'Mandou muito bem!',
    'tente_1': 'Vamos tentar novamente?',
    'tente_2': 'Quase! Tente mais uma vez.',
    'tente_3': 'Olhe com calma e tente de novo.',
    'rodada_fim': 'Muito bem! Você terminou a brincadeira!',
    'medalha': 'Uau! Você ganhou uma medalha nova!',
    'conquistas': 'Olha quantas coisas você já conquistou!',
}
for k, (m, f, pl) in CORES.items():
    FALAS[f'cor_{k}'] = f'{m}!'
    FALAS[f'encontre_{k}'] = f'Encontre a cor {f}.'
    FALAS[f'essa_{k}'] = f'Essa é a cor {f}.'
    FALAS[f'baloes_{k}'] = f'Estoure os balões {pl}!'
for k, (q, r) in OBJETOS.items():
    FALAS[f'pergunta_{k}'] = q
    FALAS[f'resposta_{k}'] = r


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--modelo')
    a = ap.parse_args()
    dart = ['// ARQUIVO GERADO por ferramentas/gerar_falas.py — não edite à mão.', '',
            '/// Texto de cada fala gravada (id = nome do MP3 em assets/audio/voz).',
            'const Map<String, String> falas = {']
    dart += [f'  {json.dumps(k)}: {json.dumps(v, ensure_ascii=False)},'.replace('"', "'") for k, v in FALAS.items()]
    dart.append('};')
    destino = RAIZ / 'lib/core/audio/falas.dart'
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_text('\n'.join(dart) + '\n', encoding='utf-8')
    if not a.modelo:
        return
    from piper import PiperVoice, SynthesisConfig
    voz = PiperVoice.load(a.modelo)
    cfg = SynthesisConfig(length_scale=1.15)  # um pouco mais devagar, para crianças
    saida = RAIZ / 'assets/audio/voz'
    saida.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        for k, v in FALAS.items():
            wav = Path(tmp) / f'{k}.wav'
            with wave.open(str(wav), 'wb') as w:
                voz.synthesize_wav(v, w, syn_config=cfg)
            subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(wav), '-af',
                            'loudnorm=I=-16:TP=-1.5,apad=pad_dur=0.1', '-ar', '22050', '-ac', '1',
                            '-b:a', '64k', str(saida / f'{k}.mp3')], check=True)
    print(len(FALAS), 'falas geradas')


if __name__ == '__main__':
    main()
