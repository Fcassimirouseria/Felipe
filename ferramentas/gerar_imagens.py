#!/usr/bin/env python3
"""Gera as ilustrações originais do app (SVG -> PNG).

Uso (a partir da raiz do projeto):  python ferramentas/gerar_imagens.py
Requer: pip install cairosvg
"""
from pathlib import Path
import cairosvg

RAIZ = Path(__file__).resolve().parent.parent
TRACO = '#4A2F27'
S = f'stroke="{TRACO}" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"'


def salvar(pasta, nome, corpo, tam=384):
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" '
           f'width="{tam}" height="{tam}">{corpo}</svg>')
    (RAIZ / 'design/svg' / f'{nome}.svg').write_text(svg, encoding='utf-8')
    destino = RAIZ / 'assets/imagens' / pasta / f'{nome}.png'
    cairosvg.svg2png(bytestring=svg.encode(), write_to=str(destino))


def c(cx, cy, r, f, extra=S):
    return f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{f}" {extra}/>'


def e(cx, cy, rx, ry, f, extra=S):
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{f}" {extra}/>'


def p(d, f, extra=S):
    return f'<path d="{d}" fill="{f}" {extra}/>'


def linha(d, cor=TRACO, w=7):
    return (f'<path d="{d}" fill="none" stroke="{cor}" stroke-width="{w}" '
            'stroke-linecap="round" stroke-linejoin="round"/>')


def olho(x, y, r=9):
    return c(x, y, r, TRACO, '') + c(x + r * .35, y - r * .35, r * .35, '#fff', '')


# ---------------- Mascote: a capivara Capi ----------------
def capi(olhos='abertos', boca='fechada'):
    pelo, claro, escuro = '#C9894F', '#E3B07A', '#8F5B33'
    s = ''
    # corpo e patas
    s += p('M58 250 C48 190 70 158 128 158 C186 158 208 190 198 250 Z', pelo)
    s += e(128, 226, 40, 34, claro, '')
    s += e(94, 244, 20, 11, escuro) + e(162, 244, 20, 11, escuro)
    # lenço amarelo e verde
    s += p('M76 172 Q128 196 180 172 L174 188 Q128 210 82 188 Z', '#2EAD62')
    s += p('M108 195 L128 222 L148 195 Q128 201 108 195 Z', '#FFD23F')
    # orelhas
    for x in (68, 188):
        s += e(x, 52, 19, 23, pelo) + e(x, 55, 9, 12, escuro, '')
    # cabeça
    s += p('M54 100 C54 52 88 36 128 36 C168 36 202 52 202 100 '
           'C202 152 176 180 128 180 C80 180 54 152 54 100 Z', pelo)
    # focinho
    s += p('M82 128 C82 104 102 98 128 98 C154 98 174 104 174 128 '
           'C174 160 156 172 128 172 C100 172 82 160 82 128 Z', claro)
    s += e(128, 114, 17, 10, escuro, '')
    s += e(121, 113, 3.5, 4.5, TRACO, '') + e(135, 113, 3.5, 4.5, TRACO, '')
    # bochechas
    s += e(72, 122, 11, 8, '#F28C8C', 'opacity="0.75"')
    s += e(184, 122, 11, 8, '#F28C8C', 'opacity="0.75"')
    if olhos == 'abertos':
        s += olho(92, 88, 11) + olho(164, 88, 11)
    elif olhos == 'piscando':
        s += linha('M81 89 Q92 95 103 89') + linha('M153 89 Q164 95 175 89')
    else:  # felizes
        s += linha('M81 93 Q92 79 103 93') + linha('M153 93 Q164 79 175 93')
    if boca == 'fechada':
        s += linha('M128 125 L128 138 M110 140 Q119 148 128 138 Q137 148 146 140', w=5)
    else:
        s += p('M109 137 Q128 132 147 137 Q146 165 128 165 Q110 165 109 137 Z', '#8C2F39')
        s += e(128, 157, 11, 6, '#F28C8C', '')
    # florzinha
    for dx, dy in ((0, -11), (11, -3), (7, 10), (-7, 10), (-11, -3)):
        s += c(178 + dx, 46 + dy, 9, '#FF7BAC', '')
    s += c(178, 46, 7, '#FFD23F', '')
    return s


# ---------------- Objetos coloridos ----------------
def estrela_pts(cx, cy, R, r, n=5):
    import math
    pts = []
    for i in range(n * 2):
        a = -math.pi / 2 + i * math.pi / n
        d = R if i % 2 == 0 else r
        pts.append(f'{cx + d * math.cos(a):.1f} {cy + d * math.sin(a):.1f}')
    return 'M' + ' L'.join(pts) + ' Z'


def maca():
    return (p('M128 78 C90 46 34 70 38 134 C42 200 92 240 128 216 C164 240 214 200 218 134 '
              'C222 70 166 46 128 78 Z', '#E53935')
            + linha('M128 78 Q126 48 142 30') + p('M136 52 Q166 22 194 40 Q170 70 136 52 Z', '#43A047')
            + e(78, 112, 14, 24, '#fff', 'opacity="0.35" transform="rotate(25 78 112)"'))


def banana():
    return (p('M42 92 C52 180 140 222 218 164 C226 158 232 168 226 178 C172 262 44 236 28 108 '
              'C27 92 40 80 42 92 Z', '#FFD600')
            + p('M28 108 L24 78 L42 74 L42 92 Z', '#8D6E3F')
            + linha('M46 132 C76 196 148 214 204 188', '#E0A800', 6))


def sol():
    import math
    s = ''
    for i in range(10):
        a = i * math.pi / 5
        s += linha(f'M{128+80*math.cos(a):.0f} {128+80*math.sin(a):.0f} '
                   f'L{128+112*math.cos(a):.0f} {128+112*math.sin(a):.0f}', '#F9A825', 15)
    return (s + c(128, 128, 66, '#FFD600') + olho(107, 116) + olho(149, 116)
            + linha('M102 144 Q128 170 154 144'))


def folha():
    return (p('M40 216 C24 110 98 34 220 34 C226 152 158 232 40 216 Z', '#43A047')
            + linha('M30 228 C80 170 130 126 188 70', '#1B5E20', 9)
            + linha('M92 165 L92 115 M128 131 L170 134 M123 135 L124 90', '#1B5E20', 6))


def sapo():
    g = '#4CAF50'
    s = e(56, 208, 34, 20, g) + e(200, 208, 34, 20, g)
    s += e(128, 156, 90, 66, g) + c(80, 84, 34, g) + c(176, 84, 34, g)
    s += e(128, 180, 52, 34, '#C5E1A5', '')
    s += c(80, 82, 20, '#fff', '') + c(176, 82, 20, '#fff', '') + olho(80, 84, 11) + olho(176, 84, 11)
    return s + linha('M76 140 Q128 176 180 140')


def laranja():
    return (c(128, 142, 90, '#FB8C00') + p('M128 56 Q150 18 196 30 Q180 72 128 56 Z', '#43A047')
            + linha('M128 58 L122 36') + c(96, 110, 16, '#fff', 'opacity="0.35"')
            + ''.join(c(x, y, 3, '#E65100', '') for x, y in
                      ((160, 130), (178, 166), (148, 192), (102, 180), (82, 150), (134, 158))))


def cenoura():
    return (p('M130 68 C92 34 100 14 116 18 C128 22 132 44 134 60 C140 24 164 8 174 22 '
              'C184 36 160 60 142 72 C176 50 204 52 202 68 C200 84 168 84 146 82 Z', '#43A047')
            + p('M92 76 C126 56 176 100 160 132 C130 190 70 238 46 242 C38 244 34 236 38 226 '
                'C50 176 62 98 92 76 Z', '#FB8C00')
            + linha('M80 128 L108 140 M66 176 L88 184 M134 112 L150 126', '#E65100', 6))


def uva():
    s = linha('M128 62 Q126 30 150 18', '#6D4C41', 10)
    s += p('M126 50 Q90 14 62 40 Q84 78 126 50 Z', '#43A047')
    for x, y in ((80, 88), (128, 82), (176, 88), (104, 128), (152, 128), (80, 128),
                 (176, 128), (104, 168), (152, 168), (128, 206)):
        s += c(x, y, 27, '#8E24AA') + c(x - 9, y - 9, 6, '#fff', 'opacity="0.45"')
    return s


def porquinho():
    r, esc = '#F48FB1', '#EC6A99'
    return (p('M52 88 L48 30 L104 56 Z', esc) + p('M204 88 L208 30 L152 56 Z', esc)
            + c(128, 140, 94, r) + olho(92, 114) + olho(164, 114) + e(128, 166, 44, 32, esc)
            + e(113, 166, 7, 12, TRACO, '') + e(143, 166, 7, 12, TRACO, '')
            + linha('M104 208 Q128 222 152 208', w=6))


def brigadeiro():
    import random
    rnd = random.Random(7)
    s = p('M44 148 L212 148 L188 232 L68 232 Z', '#FFF3E0')
    s += linha('M84 162 L92 222 M128 162 L128 222 M172 162 L164 222', '#FFB74D', 6)
    s += c(128, 116, 84, '#6D4023')
    for _ in range(46):
        x, y = rnd.randint(68, 186), rnd.randint(52, 168)
        if (x - 128) ** 2 + (y - 116) ** 2 < 68 ** 2:
            s += linha(f'M{x} {y} l{rnd.randint(-9,9)} {rnd.randint(-9,9)}', '#3E2314', 7)
    return s


def nuvem():
    return p('M68 196 C22 196 14 134 62 124 C52 70 122 46 148 92 C178 62 228 88 208 130 '
             'C252 140 240 196 196 196 Z', '#FFFFFF')


def pneu():
    import math
    s = c(128, 128, 106, '#263238') + c(128, 128, 62, '#CFD8DC') + c(128, 128, 22, '#90A4AE')
    for i in range(14):
        a = i * math.pi / 7
        s += linha(f'M{128+78*math.cos(a):.0f} {128+78*math.sin(a):.0f} '
                   f'L{128+100*math.cos(a+.14):.0f} {128+100*math.sin(a+.14):.0f}', '#546E7A', 10)
    for i in range(5):
        a = i * 2 * math.pi / 5
        s += c(round(128 + 42 * math.cos(a)), round(128 + 42 * math.sin(a)), 8, '#546E7A', '')
    return s


def baleia():
    b = '#1E88E5'
    return (p('M22 140 C22 82 74 62 130 74 C176 84 190 120 202 118 C210 112 204 78 182 68 '
              'C206 56 222 70 224 84 C230 68 248 62 250 76 C250 100 238 100 234 120 '
              'C226 186 180 218 116 214 C58 210 22 184 22 140 Z', b)
            + p('M28 164 C70 172 130 174 186 164 C170 198 136 208 108 208 C68 206 40 190 28 164 Z', '#BBDEFB', '')
            + olho(68, 128, 11) + linha('M34 156 Q56 166 80 156')
            + linha('M104 64 Q100 30 76 34 M104 64 Q112 24 136 34', '#4FC3F7', 9))


def morango():
    s = p('M128 236 C70 204 28 146 40 100 C52 62 100 62 128 82 C156 62 204 62 216 100 '
          'C228 146 186 204 128 236 Z', '#E53935')
    s += p(estrela_pts(128, 72, 52, 20), '#43A047') + linha('M128 62 L134 28', '#2E7D32', 10)
    for x, y in ((84, 122), (128, 128), (172, 122), (102, 160), (154, 160), (128, 192)):
        s += e(x, y, 4, 7, '#FFEB3B', '')
    return s


# ---------------- Ícones dos módulos ----------------
def texto(x, y, t, tam, cor):
    return (f'<text x="{x}" y="{y}" font-family="DejaVu Sans" font-weight="bold" font-size="{tam}" '
            f'text-anchor="middle" fill="{cor}" stroke="{TRACO}" stroke-width="3">{t}</text>')


def m_cores():
    s = p('M128 30 C60 30 22 80 26 134 C32 200 96 236 140 222 C166 214 140 184 162 170 '
          'C186 156 232 188 232 126 C232 68 188 30 128 30 Z', '#FFE0B2')
    for x, y, cor in ((76, 96, '#E53935'), (126, 68, '#FFD600'), (180, 90, '#43A047'),
                      (70, 152, '#1E88E5'), (110, 188, '#8E24AA')):
        s += c(x, y, 22, cor)
    return s


def m_letras():
    return texto(68, 160, 'A', 110, '#E53935') + texto(148, 196, 'B', 110, '#1E88E5') + texto(196, 112, 'C', 100, '#43A047')


def m_numeros():
    return texto(62, 170, '1', 120, '#8E24AA') + texto(128, 140, '2', 120, '#FB8C00') + texto(198, 182, '3', 120, '#43A047')


def m_silabas():
    s = f'<rect x="14" y="80" width="112" height="100" rx="20" fill="#FFD600" {S}/>'
    s += f'<rect x="130" y="80" width="112" height="100" rx="20" fill="#4FC3F7" {S}/>'
    return s + texto(70, 148, 'BO', 56, '#fff') + texto(186, 148, 'LA', 56, '#fff')


def m_formas():
    return (c(74, 82, 52, '#E53935') + f'<rect x="136" y="36" width="92" height="92" fill="#1E88E5" {S}/>'
            + p('M128 126 L192 230 L64 230 Z', '#FFD600'))


def m_memoria():
    s = f'<rect x="24" y="56" width="100" height="144" rx="18" fill="#7E57C2" {S}/>'
    s += f'<rect x="132" y="56" width="100" height="144" rx="18" fill="#FFFFFF" {S}/>'
    return s + texto(74, 152, '?', 80, '#fff') + p(estrela_pts(182, 128, 40, 18), '#FFD600')


def m_quebra():
    d = ('M50 70 L104 70 C92 34 152 34 140 70 L194 70 L194 122 C230 110 230 170 194 158 '
         'L194 214 L50 214 Z')
    return p(d, '#26A69A')


def m_animais():
    pelo = '#FFB74D'
    return (p('M50 108 L54 34 L108 70 Z', pelo) + p('M206 108 L202 34 L148 70 Z', pelo)
            + c(128, 142, 88, pelo) + olho(96, 126) + olho(160, 126)
            + p('M116 156 L140 156 L128 170 Z', '#EC6A99')
            + linha('M128 170 Q114 190 100 178 M128 170 Q142 190 156 178', w=6)
            + linha('M82 160 L26 150 M82 176 L30 190 M174 160 L230 150 M174 176 L226 190', w=4))


def m_desenho():
    return (p('M40 216 L58 152 L170 40 L216 86 L104 198 Z', '#FFD600')
            + p('M40 216 L58 152 L104 198 Z', '#FFE0B2') + p('M40 216 L48 188 L68 208 Z', TRACO)
            + p('M170 40 L188 22 C196 16 240 58 232 70 L216 86 Z', '#F48FB1')
            + linha('M92 228 Q130 196 160 224 T226 214', '#1E88E5', 11))


OBJETOS = dict(maca=maca, banana=banana, sol=sol, folha=folha, sapo=sapo, laranja=laranja,
               cenoura=cenoura, uva=uva, porquinho=porquinho, brigadeiro=brigadeiro,
               nuvem=nuvem, pneu=pneu, baleia=baleia, morango=morango)
MODULOS = dict(cores=m_cores, letras=m_letras, numeros=m_numeros, silabas=m_silabas,
               formas=m_formas, memoria=m_memoria, quebra=m_quebra, animais=m_animais,
               desenho=m_desenho)


def main():
    for nome, args in dict(capi=('abertos', 'fechada'), capi_piscando=('piscando', 'fechada'),
                           capi_falando=('abertos', 'aberta'), capi_feliz=('felizes', 'aberta')).items():
        salvar('mascote', nome, capi(*args), 512)
    for nome, f in OBJETOS.items():
        salvar('objetos', nome, f())
    for nome, f in MODULOS.items():
        salvar('modulos', nome, f(), 256)
    fundo = '<rect width="256" height="256" fill="#FFC83D"/>'
    salvar('icone', 'icone_512', fundo + f'<g transform="translate(0 6)">{capi()}</g>', 512)


if __name__ == '__main__':
    main()
