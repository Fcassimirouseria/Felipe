#!/usr/bin/env python3
"""Sintetiza os efeitos sonoros originais. Requer numpy e ffmpeg."""
import subprocess, tempfile, wave
from pathlib import Path
import numpy as np

SR = 22050
SAIDA = Path(__file__).resolve().parent.parent / 'assets/audio/efeitos'


def nota(f, dur, vol=.5, decai=6.0, f_fim=None):
    t = np.arange(int(SR * dur)) / SR
    freq = np.linspace(f, f_fim or f, t.size)
    fase = 2 * np.pi * np.cumsum(freq) / SR
    onda = np.sin(fase) + .25 * np.sin(2 * fase) + .08 * np.sin(3 * fase)
    env = np.minimum(1, t / .008) * np.exp(-decai * t) * np.minimum(1, (dur - t) / .02)
    return vol * onda * env / 1.33


def seq(*partes):
    """partes = (inicio_em_segundos, amostras)"""
    n = max(int(i * SR) + a.size for i, a in partes)
    out = np.zeros(n)
    for i, a in partes:
        k = int(i * SR)
        out[k:k + a.size] += a
    return np.clip(out, -1, 1)


DO, RE, MI, SOL, LA, DO2, MI2, SOL2 = 523.25, 587.33, 659.25, 783.99, 880, 1046.5, 1318.5, 1568
EFEITOS = {
    'toque': nota(700, .09, .35, 25, 950),
    'acerto': seq((0, nota(MI, .2)), (.1, nota(SOL, .2)), (.2, nota(DO2, .45))),
    'tentar': seq((0, nota(392, .22, .3, 8)), (.18, nota(330, .35, .3, 7))),
    'pop': nota(300, .12, .6, 22, 1100),
    'mistura': seq(*[(i * .09, nota(f, .16, .3, 14, f * 1.6)) for i, f in enumerate((220, 300, 260, 380, 340, 460))]),
    'comemoracao': seq((0, nota(DO, .18)), (.14, nota(MI, .18)), (.28, nota(SOL, .18)),
                       (.42, nota(DO2, .7, .45, 3)), (.42, nota(MI2, .7, .25, 3)), (.62, nota(SOL2, .6, .2, 4))),
    'abertura': seq(*[(i * .22, nota(f, .5, .25, 4)) for i, f in enumerate((DO, MI, SOL, LA, SOL, DO2))]),
}

SAIDA.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory() as tmp:
    for nome, a in EFEITOS.items():
        wav = Path(tmp) / f'{nome}.wav'
        with wave.open(str(wav), 'wb') as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
            w.writeframes((a * 32767).astype(np.int16).tobytes())
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(wav), '-b:a', '64k',
                        str(SAIDA / f'{nome}.mp3')], check=True)
