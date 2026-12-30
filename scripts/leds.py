#!/usr/bin/env python3
"""Pinta os LEDs (placa e water cooler) com a cor que mais aparece no wallpaper.

  leds.py           aplica a cor
  leds.py --ver     só mostra a cor escolhida
  leds.py --teste   acende vermelho, verde e azul, um de cada vez
"""
import colorsys, pathlib, re, subprocess, sys, time

# se o --teste mostrar cores trocadas, mude a ordem aqui (ex.: "GRB" ou "RBG")
ORDEM = "RGB"


def enviar(rgb):
    canais = dict(zip("RGB", rgb))
    color = "".join(f"{canais[c]:02X}" for c in ORDEM)
    subprocess.run(["openrgb", "-d", "0", "-m", "static", "-c", color],
                   stdout=subprocess.DEVNULL, timeout=20)


def cor_dominante(img):
    out = subprocess.run(["magick", f"{img}[0]", "-resize", "120x120!", "-colors", "24",
                          "-depth", "8", "-format", "%c", "histogram:info:-"],
                         capture_output=True, text=True, timeout=30, check=True).stdout
    faixas = [[0.0, 0.0] for _ in range(12)]          # peso e soma das matizes
    total = colorido = 0
    for n, code in re.findall(r"(\d+):.*?#([0-9A-Fa-f]{6})", out):
        n = int(n)
        h, s, v = colorsys.rgb_to_hsv(*(int(code[i:i + 2], 16) / 255 for i in (0, 2, 4)))
        total += n
        if s < 0.25 or v < 0.18:                       # branco, cinza e preto não contam
            continue
        colorido += n
        peso = n * s * v
        faixa = faixas[int(h * 12 + 0.5) % 12]
        faixa[0] += peso
        faixa[1] += peso * (h - 1 if h > 23 / 24 else h)
    if not total or colorido / total < 0.08:           # imagem quase sem cor: branco
        return (255, 255, 255)
    peso, soma = max(faixas, key=lambda f: f[0])
    return tuple(round(c * 255) for c in colorsys.hsv_to_rgb((soma / peso) % 1, 1, 1))


if "--teste" in sys.argv:
    for nome, rgb in (("vermelho", (255, 0, 0)), ("verde", (0, 255, 0)), ("azul", (0, 0, 255))):
        print("agora deve estar:", nome, flush=True)
        enviar(rgb)
        time.sleep(5)
    sys.exit()

atual = (pathlib.Path.home() / ".cache/current_wallpaper").read_text().strip()
rgb = cor_dominante(atual)
if "--ver" in sys.argv:
    print("#%02X%02X%02X" % rgb)
else:
    enviar(rgb)
