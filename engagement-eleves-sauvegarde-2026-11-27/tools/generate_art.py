#!/usr/bin/env python3
"""Génère tout le pixel art original du jeu ENGAGEMENT DES ÉLÈVES.

Rendu logique 640×360, palette 16 bits chaleureuse, sprites 32×48 (24 poses),
portraits 64×64, sept décors détaillés, écran de titre et icônes PWA.
Aucune ressource tierce n'est redistribuée. Python + Pillow uniquement.
"""
from __future__ import annotations

import json
import math
import os
import random
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets"
W, H = 640, 360
FW, FH = 32, 48

C = {
    "ink": (38, 30, 42), "ink2": (61, 47, 60),
    "wall": (232, 216, 184), "wall_hi": (248, 236, 210), "wall_lo": (205, 185, 153),
    "wood": (168, 111, 71), "wood_hi": (202, 145, 98), "wood_lo": (120, 75, 48),
    "floor": (186, 138, 94), "floor_lo": (151, 106, 68),
    "bordeaux": (124, 43, 60), "bordeaux_hi": (168, 68, 85), "bordeaux_lo": (82, 28, 42),
    "cream": (243, 230, 200), "cream_lo": (216, 199, 166),
    "teal": (63, 125, 120), "teal_hi": (101, 179, 165), "teal_lo": (42, 86, 84),
    "green": (63, 122, 74), "green_hi": (111, 174, 99), "green_lo": (40, 82, 50),
    "sky": (143, 196, 217), "sky_hi": (196, 226, 235), "gold": (233, 189, 109),
    "paper": (247, 241, 224), "red": (181, 71, 71), "blue": (78, 108, 156),
    "violet": (128, 96, 150), "rose": (197, 126, 143), "shadow": (70, 48, 48),
}

# Polices minuscules 3×5, uniquement pour les titres courts affichés dans le décor.
GLYPH = {
    "A": ["010", "101", "111", "101", "101"], "B": ["110", "101", "110", "101", "110"],
    "C": ["011", "100", "100", "100", "011"], "D": ["110", "101", "101", "101", "110"],
    "E": ["111", "100", "110", "100", "111"], "F": ["111", "100", "110", "100", "100"],
    "G": ["011", "100", "101", "101", "011"], "H": ["101", "101", "111", "101", "101"],
    "I": ["111", "010", "010", "010", "111"], "J": ["001", "001", "001", "101", "010"],
    "K": ["101", "101", "110", "101", "101"], "L": ["100", "100", "100", "100", "111"],
    "M": ["101", "111", "111", "101", "101"], "N": ["101", "111", "111", "111", "101"],
    "O": ["010", "101", "101", "101", "010"], "P": ["110", "101", "110", "100", "100"],
    "Q": ["010", "101", "101", "111", "011"], "R": ["110", "101", "110", "101", "101"],
    "S": ["011", "100", "010", "001", "110"], "T": ["111", "010", "010", "010", "010"],
    "U": ["101", "101", "101", "101", "111"], "V": ["101", "101", "101", "101", "010"],
    "W": ["101", "101", "111", "111", "101"], "X": ["101", "101", "010", "101", "101"],
    "Y": ["101", "101", "010", "010", "010"], "Z": ["111", "001", "010", "100", "111"],
    "0": ["111", "101", "101", "101", "111"], "1": ["010", "110", "010", "010", "111"],
    "2": ["110", "001", "010", "100", "111"], "3": ["110", "001", "010", "001", "110"],
    "4": ["101", "101", "111", "001", "001"], "5": ["111", "100", "110", "001", "110"],
    "6": ["011", "100", "110", "101", "010"], "7": ["111", "001", "010", "010", "010"],
    "8": ["010", "101", "010", "101", "010"], "9": ["010", "101", "011", "001", "110"],
    "-": ["000", "000", "111", "000", "000"], ".": ["000", "000", "000", "000", "010"],
    "?": ["110", "001", "010", "000", "010"], "!": ["010", "010", "010", "000", "010"],
    "+": ["000", "010", "111", "010", "000"], " ": ["000", "000", "000", "000", "000"],
}


def px(draw: ImageDraw.ImageDraw, x: int, y: int, *args) -> None:
    """Accepte px(d,x,y,couleur,w,h) et px(d,x,y,w,h,couleur)."""
    if isinstance(args[0], tuple):
        color, w, h = args[0], args[1] if len(args) > 1 else 1, args[2] if len(args) > 2 else 1
    else:
        w, h, color = args[0], args[1], args[2] if len(args) > 2 else C["ink"]
    draw.rectangle([int(x), int(y), int(x) + int(w) - 1, int(y) + int(h) - 1], fill=color)


def word(draw: ImageDraw.ImageDraw, x: int, y: int, text: str, color, scale: int = 1) -> None:
    for char in text.upper():
        glyph = GLYPH.get(char, GLYPH[" "])
        for row, bits in enumerate(glyph):
            for col, bit in enumerate(bits):
                if bit == "1":
                    px(draw, x + col * scale, y + row * scale, color, scale, scale)
        x += 4 * scale


def dither(draw: ImageDraw.ImageDraw, x: int, y: int, w: int, h: int, a, b, step: int = 4) -> None:
    for j in range(h):
        for i in range(w):
            c = a if ((i // step + j // step) % 2 == 0) else b
            px(draw, x + i, y + j, c)


def outlined(draw: ImageDraw.ImageDraw, box, fill, outline=C["ink"], width=1) -> None:
    draw.rectangle(box, fill=fill, outline=outline, width=width)


def new() -> tuple[Image.Image, ImageDraw.ImageDraw]:
    img = Image.new("RGB", (W, H), C["wall"])
    return img, ImageDraw.Draw(img)


def save(img: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path)


def wall_floor(draw: ImageDraw.ImageDraw, floor_y: int = 232, wall=None) -> None:
    base = wall or C["wall"]
    dither(draw, 0, 0, W, floor_y, base, C["wall_hi"], 8)
    px(draw, 0, floor_y - 26, C["wood_lo"], W, 4)
    px(draw, 0, floor_y - 22, C["wood"], W, 22)
    px(draw, 0, floor_y - 22, C["wood_hi"], W, 2)
    for x in range(0, W, 64):
        px(draw, x, floor_y - 20, C["wood_lo"], 1, 20)
    dither(draw, 0, floor_y, W, H - floor_y, C["floor"], C["floor_lo"], 6)
    for y in range(floor_y + 8, H, 26):
        px(draw, 0, y, C["floor_lo"], W, 1)
    for x in range(-40, W + 40, 84):
        draw.line([(x, H), (x + 34, floor_y)], fill=C["floor_lo"], width=1)


def ceiling(draw: ImageDraw.ImageDraw) -> None:
    px(draw, 0, 0, W, 12, C["wall_lo"])
    px(draw, 0, 10, W, 3, C["wood_lo"])
    for x in (110, 320, 530):
        px(draw, x - 18, 12, 36, 3, C["ink2"])
        px(draw, x - 12, 15, 24, 6, C["gold"])
        px(draw, x - 16, 21, 32, 2, C["ink"])
        for dx in range(-13, 14, 5):
            px(draw, x + dx, 23, C["gold"], 1, 7)


def window(draw: ImageDraw.ImageDraw, x: int, y: int, w: int = 108, h: int = 104) -> None:
    outlined(draw, [x - 3, y - 3, x + w + 3, y + h + 3], C["cream_lo"], C["ink"], 2)
    dither(draw, x, y, w, h, C["sky"], C["sky_hi"], 7)
    px(draw, x, y + 62, w, h - 62, C["green_lo"])
    for i in range(0, w, 9):
        px(draw, x + i, y + 62 + (i % 3) * 3, 5, 8, C["green"] if i % 2 else C["green_hi"])
    px(draw, x + w // 2 - 2, y, 4, h, C["cream"])
    px(draw, x, y + h // 2 - 2, w, 4, C["cream"])
    px(draw, x, y, w, 2, C["ink2"])
    # rideaux
    for side in (0, 1):
        cx = x - 6 if side == 0 else x + w + 2
        for j in range(h + 12):
            wobble = int(2 * math.sin(j / 6))
            px(draw, cx + wobble, y - 6 + j, 7, 1, C["bordeaux"] if side == 0 else C["teal"])
    px(draw, x + w // 2 - 24, y - 8, 48, 3, C["wood_lo"])


def poster(draw: ImageDraw.ImageDraw, x: int, y: int, w: int, h: int, label: str, accent) -> None:
    outlined(draw, [x, y, x + w, y + h], C["paper"], C["ink"], 2)
    px(draw, x + 3, y + 3, w - 6, 3, accent)
    word(draw, x + 5, y + 10, label, C["ink"], 1)
    for i in range(3):
        px(draw, x + 5, y + 22 + i * 8, w - 22, 2, C["wall_lo"])
        px(draw, x + w - 16, y + 22 + i * 8, 10, 2, accent)
    px(draw, x + 5, y + h - 6, w - 10, 2, C["ink2"])


def bookshelf(draw: ImageDraw.ImageDraw, x: int, y: int, w: int, h: int) -> None:
    outlined(draw, [x, y, x + w, y + h], C["wood_lo"], C["ink"], 2)
    px(draw, x + 2, y + 2, w - 4, h - 4, C["wood"])
    colors = [C["bordeaux"], C["teal"], C["gold"], C["blue"], C["green"], C["violet"]]
    for shelf in range(4):
        sy = y + 4 + shelf * (h - 8) // 4
        px(draw, x + 2, sy + (h - 8) // 4 - 3, w - 4, 3, C["wood_lo"])
        bx = x + 5
        rnd = random.Random(x * 31 + shelf * 7 + y)
        while bx < x + w - 8:
            bw = rnd.choice([3, 4, 5, 6])
            bh = rnd.randint(15, 22)
            col = rnd.choice(colors)
            outlined(draw, [bx, sy + 1, bx + bw, sy + bh], col, C["ink"], 1)
            px(draw, bx + 1, sy + 3, bw - 2, 1, C["cream"])
            bx += bw + 1


def plant(draw: ImageDraw.ImageDraw, x: int, y: int, scale: int = 1) -> None:
    px(draw, x - 8 * scale, y - 12 * scale, 16 * scale, 12 * scale, C["wood"])
    px(draw, x - 9 * scale, y - 14 * scale, 18 * scale, 3 * scale, C["wood_hi"])
    px(draw, x - 7 * scale, y - 11 * scale, 14 * scale, 2 * scale, C["wood_lo"])
    for dx, dy in [(0, -30), (-9, -24), (8, -25), (-5, -38), (6, -37), (0, -44)]:
        px(draw, x + dx * scale - 2 * scale, y + dy * scale, 5 * scale, 9 * scale, C["green"], 0)
        px(draw, x + dx * scale, y + dy * scale, 2 * scale, 6 * scale, C["green_hi"])
    px(draw, x - 2 * scale, y - 40 * scale, 4 * scale, 28 * scale, C["green_lo"])


def table_chair(draw: ImageDraw.ImageDraw, x: int, y: int, accent=C["teal"], worktop=False) -> None:
    """Table centrée sur x, chaise centrée derrière (au-dessus). Aucun flottement."""
    # chaise (dossier puis assise, pieds au sol)
    outlined(draw, [x - 11, y - 40, x + 11, y - 22], C["wood_lo"], C["ink"], 1)
    px(draw, x - 9, y - 38, 18, 12, C["wood"])
    px(draw, x - 9, y - 38, 18, 2, C["wood_hi"])
    px(draw, x - 13, y - 22, 26, 6, C["wood_hi"])
    px(draw, x - 12, y - 16, 3, 18, C["wood_lo"])
    px(draw, x + 9, y - 16, 3, 18, C["wood_lo"])
    # table
    top = C["wood_hi"] if not worktop else C["teal_lo"]
    outlined(draw, [x - 34, y - 8, x + 34, y + 8], top, C["ink"], 2)
    px(draw, x - 32, y - 6, 64, 2, C["cream"] if worktop else C["wood"])
    px(draw, x - 32, y + 5, 64, 2, C["wood_lo"])
    px(draw, x - 30, y + 8, 4, 26, C["wood_lo"])
    px(draw, x + 26, y + 8, 4, 26, C["wood_lo"])
    px(draw, x - 30, y + 32, 60, 2, C["shadow"])
    # objets posés (pas de flottement : toujours sur le plateau)
    px(draw, x - 24, y - 5, 12, 5, C["paper"])
    px(draw, x - 23, y - 4, 10, 1, C["ink2"])
    px(draw, x + 12, y - 6, 8, 6, accent)
    px(draw, x + 13, y - 5, 6, 1, C["cream"])
    px(draw, x + 2, y - 4, 6, 3, C["bordeaux"])


def board(draw: ImageDraw.ImageDraw, x: int, y: int, w: int, h: int, title: str) -> None:
    outlined(draw, [x - 4, y - 4, x + w + 4, y + h + 4], C["wood_lo"], C["ink"], 2)
    px(draw, x, y, w, h, C["teal_lo"])
    dither(draw, x + 1, y + 1, w - 2, h - 2, C["teal_lo"], C["teal"], 9)
    word(draw, x + 8, y + 8, title, C["cream"], 2)
    px(draw, x + 8, y + 28, w - 16, 2, C["cream_lo"])
    for i in range(3):
        px(draw, x + 10, y + 38 + i * 12, 60 + i * 14, 2, C["teal_hi"])
    px(draw, x + w - 70, y + 34, 40, 30, C["ink2"])
    px(draw, x + w - 66, y + 38, 32, 22, C["paper"])
    px(draw, x + w - 62, y + 42, 24, 2, C["bordeaux"])
    px(draw, x + w - 62, y + 48, 18, 2, C["ink2"])


def lamp(draw: ImageDraw.ImageDraw, x: int, y: int) -> None:
    px(draw, x - 2, y - 26, 4, 26, C["ink2"])
    px(draw, x - 14, y - 34, 28, 8, C["gold"])
    px(draw, x - 12, y - 32, 24, 2, C["cream"])
    px(draw, x - 10, y - 26, 20, 2, C["wall_lo"])


def build_room(name: str, seed: int) -> Image.Image:
    random.seed(seed)
    img, d = new()
    wall_floor(d)
    ceiling(d)
    if name == "classe":
        board(d, 206, 40, 228, 92, "APPRENDRE")
        window(d, 34, 42, 104, 104)
        window(d, 502, 42, 104, 104)
        poster(d, 156, 148, 74, 58, "LIRE", C["bordeaux"])
        poster(d, 410, 148, 74, 58, "ESSAI", C["teal"])
        bookshelf(d, 8, 152, 34, 78)
        plant(d, 612, 276)
        for row, y in enumerate((150, 206, 262, 318)):
            for col, x in enumerate((92, 224, 356, 488)):
                table_chair(d, x, y, [C["teal"], C["bordeaux"], C["gold"], C["green"]][col])
        lamp(d, 320, 34)
    elif name == "ulis":
        board(d, 214, 38, 212, 84, "ETAPES")
        window(d, 40, 42, 92, 96)
        poster(d, 150, 146, 70, 54, "CALM", C["teal"])
        poster(d, 420, 146, 70, 54, "AIDE", C["bordeaux"])
        bookshelf(d, 8, 146, 42, 86)
        bookshelf(d, 590, 146, 42, 86)
        plant(d, 620, 280)
        for y in (176, 272):
            for x in (112, 256, 400, 544):
                table_chair(d, x, y, C["teal"], worktop=True)
        # équipements adaptés posés sur le mur
        outlined(d, [462, 40, 534, 78], C["paper"], C["ink"], 2)
        for i in range(4):
            px(d, 468, 45 + i * 8, 20 + i * 6, 2, C["bordeaux"] if i % 2 else C["teal"])
        px(d, 500, 46, 28, 26, C["ink2"])
        px(d, 503, 49, 22, 20, C["sky"])
    elif name == "techno":
        board(d, 208, 38, 224, 84, "PROJET")
        window(d, 36, 42, 96, 96)
        bookshelf(d, 8, 146, 36, 88)
        bookshelf(d, 596, 146, 36, 88)
        poster(d, 146, 146, 66, 52, "ROBOT", C["gold"])
        poster(d, 428, 146, 66, 52, "TEST", C["teal"])
        for y in (182, 278):
            for x in (128, 320, 512):
                table_chair(d, x, y, C["gold"], worktop=True)
                px(d, x - 18, y - 7, 12, 5, C["ink2"])
                px(d, x - 16, y - 5, 8, 2, C["teal_hi"])
                px(d, x + 14, y - 9, 8, 7, C["red"])
        plant(d, 46, 286)
    elif name == "professeurs":
        board(d, 226, 36, 190, 84, "SUIVI")
        window(d, 48, 42, 100, 96)
        window(d, 492, 42, 100, 96)
        bookshelf(d, 8, 148, 44, 84)
        bookshelf(d, 588, 148, 44, 84)
        for x in (216, 424):
            table_chair(d, x, 214, C["bordeaux"])
        px(d, 292, 150, 56, 42, C["ink2"])
        px(d, 296, 154, 48, 34, C["paper"])
        for i in range(4):
            px(d, 300, 158 + i * 7, 40, 2, C["teal"] if i % 2 else C["bordeaux"])
        plant(d, 610, 282)
        lamp(d, 320, 32)
    elif name == "regulation":
        dither(d, 0, 0, W, 232, (238, 226, 204), C["wall_hi"], 10)
        window(d, 92, 40, 120, 104)
        window(d, 428, 40, 120, 104)
        poster(d, 258, 146, 64, 52, "SOUFFLE", C["teal"])
        plant(d, 34, 276, 2)
        plant(d, 606, 276, 2)
        for x, y in ((180, 218), (320, 218), (460, 218)):
            outlined(d, [x - 30, y - 14, x + 30, y + 22], C["teal_lo"], C["ink"], 2)
            px(d, x - 26, y - 10, 52, 30, C["teal"])
            px(d, x - 26, y + 14, 52, 6, C["teal_lo"])
            px(d, x - 24, y - 8, 48, 4, C["teal_hi"])
            px(d, x - 28, y + 22, 4, 12, C["wood_lo"])
            px(d, x + 24, y + 22, 4, 12, C["wood_lo"])
        lamp(d, 320, 30)
    elif name == "neuro":
        board(d, 214, 38, 212, 88, "CERVEAU")
        window(d, 34, 42, 92, 96)
        window(d, 514, 42, 92, 96)
        # schéma de circuits simplifié, décoratif
        px(d, 240, 148, 160, 62, C["ink2"])
        px(d, 244, 152, 152, 54, C["paper"])
        for i in range(5):
            x0 = 256 + i * 28
            px(d, x0, 174 + (i % 2) * 12, 12, 12, [C["bordeaux"], C["teal"], C["gold"], C["blue"], C["green"]][i])
            if i:
                d.line([(x0 - 16, 180), (x0, 180)], fill=C["ink"], width=2)
        for x in (168, 472):
            table_chair(d, x, 262, C["violet"], worktop=True)
            px(d, x - 14, 244, 28, 6, C["ink2"])
            px(d, x - 12, 246, 24, 3, C["teal_hi"])
        plant(d, 610, 288)
    elif name == "bibliotheque":
        for x in (18, 122, 398, 502):
            bookshelf(d, x, 34, 100, 172)
        window(d, 248, 40, 144, 86)
        for x in (232, 408):
            table_chair(d, x, 258, C["gold"])
        for i, x in enumerate((64, 176, 464, 576)):
            lamp(d, x, 214)
        poster(d, 268, 138, 104, 50, "SCIENCE", C["bordeaux"])
        plant(d, 320, 314)
    else:
        raise ValueError(name)
    # ombre douce au pied du mur pour ancrer les meubles
    px(d, 0, 229, W, 3, (120, 86, 62))
    return img


def sprite_sheet(teacher: bool, index: int, colors: tuple) -> Image.Image:
    skin, hair, top, bottom, accent = colors
    img = Image.new("RGBA", (FW * 12, FH * 2), (0, 0, 0, 0))
    jacket = C["bordeaux"] if teacher else top
    jacket_hi = C["bordeaux_hi"] if teacher else tuple(min(255, c + 28) for c in top)
    shirt = C["cream"] if teacher else accent
    for frame in range(24):
        ox, oy = (frame % 12) * FW, (frame // 12) * FH
        d = ImageDraw.Draw(img)
        sitting = frame >= 18
        lean = [0, -1, 0, 0, 1, 0, -1, 0, 1, 0, -1, 0][frame % 12]
        # ombre portée
        px(d, ox + 10, oy + 45, 12, 2, (60, 42, 42, 110))
        # jambes (debout) ou jambes assises
        if not sitting:
            px(d, ox + 12, oy + 34, 4, 11, bottom)
            px(d, ox + 18, oy + 34, 4, 11, bottom)
            px(d, ox + 11, oy + 44, 6, 2, C["ink"])
            px(d, ox + 17, oy + 44, 6, 2, C["ink"])
        else:
            px(d, ox + 12, oy + 36, 5, 7, bottom)
            px(d, ox + 18, oy + 36, 5, 7, bottom)
            px(d, ox + 10, oy + 42, 14, 2, C["ink"])
        # torse
        px(d, ox + 10 + lean, oy + 20, 13, 17, jacket, 0)
        px(d, ox + 10 + lean, oy + 20, 3, 17, jacket_hi)
        px(d, ox + 21 + lean, oy + 20, 2, 17, C["bordeaux_lo"] if teacher else tuple(max(0, c - 24) for c in top))
        px(d, ox + 15 + lean, oy + 20, 3, 13, shirt)
        px(d, ox + 16 + lean, oy + 30, 2, 2, C["gold"] if teacher else accent)
        # bras selon action
        if frame in (12, 13, 19):
            px(d, ox + 9 + lean, oy + 24, 3, 8, jacket)
            px(d, ox + 22 + lean, oy + 26, 4, 4, skin)
        elif frame in (14, 22):
            px(d, ox + 8 + lean, oy + 22, 3, 7, jacket)
            px(d, ox + 23 + lean, oy + 21, 3, 7, jacket)
        else:
            px(d, ox + 8 + lean, oy + 24, 3, 10, jacket)
            px(d, ox + 23 + lean, oy + 24, 3, 10, jacket)
        # tête
        hy = 7 + (1 if frame in (16, 20, 21) else 0)
        px(d, ox + 11 + lean, oy + hy, 12, 12, skin, 0)
        px(d, ox + 11 + lean, oy + hy, 12, 2, tuple(min(255, c + 18) for c in skin))
        px(d, ox + 10 + lean, oy + hy - 2, 14, 4, hair)
        px(d, ox + 10 + lean, oy + hy - 1, 3, 6, hair)
        if frame in (3, 4, 5, 9, 10, 11):
            px(d, ox + 13 + lean, oy + hy + 5, 2, 2, C["ink"])
        else:
            px(d, ox + 13 + lean, oy + hy + 5, 2, 2, C["ink"])
            px(d, ox + 19 + lean, oy + hy + 5, 2, 2, C["ink"])
            if frame in (14, 22):
                px(d, ox + 16 + lean, oy + hy + 9, 3, 1, C["red"])
        if index % 5 == 2:  # lunettes discrètes
            px(d, ox + 12 + lean, oy + hy + 4, 4, 1, C["ink"])
            px(d, ox + 18 + lean, oy + hy + 4, 4, 1, C["ink"])
        if index % 7 == 4:  # casque audio posé (pas flottant)
            px(d, ox + 9 + lean, oy + hy + 1, 2, 6, C["teal_lo"])
            px(d, ox + 23 + lean, oy + hy + 1, 2, 6, C["teal_lo"])
            px(d, ox + 9 + lean, oy + hy - 1, 16, 2, C["teal_lo"])
        # contour général
        d.rectangle([ox + 10 + lean, oy + hy, ox + 22 + lean, oy + hy + 12], outline=C["ink"], width=1)
    return img


def portrait(index: int, colors: tuple, teacher=False) -> Image.Image:
    skin, hair, top, _, accent = colors
    img = Image.new("RGB", (64, 64), C["wall_lo"])
    d = ImageDraw.Draw(img)
    dither(d, 0, 0, 64, 64, C["wall_lo"], C["wall_hi"], 5)
    d.ellipse([4, 2, 60, 58], fill=C["cream_lo"], outline=C["ink"], width=2)
    jacket = C["bordeaux"] if teacher else top
    px(d, 10, 44, 44, 20, jacket)
    px(d, 18, 44, 10, 12, C["cream"] if teacher else accent)
    px(d, 20, 12, 24, 28, skin, 0)
    px(d, 19, 8, 26, 8, hair)
    px(d, 19, 10, 5, 12, hair)
    px(d, 40, 10, 5, 10, hair)
    d.rectangle([20, 12, 44, 40], outline=C["ink"], width=1)
    mood = index % 4
    px(d, 25, 24, 4, 3, C["ink"])
    px(d, 36, 24, 4, 3, C["ink"])
    px(d, 26, 22, 2, 1, C["paper"])
    px(d, 37, 22, 2, 1, C["paper"])
    if mood == 0:
        d.arc([28, 28, 38, 36], 10, 170, fill=C["ink"], width=2)
    elif mood == 1:
        px(d, 29, 33, 8, 1, C["ink"])
    elif mood == 2:
        d.arc([28, 31, 38, 38], 190, 350, fill=C["ink"], width=2)
    else:
        px(d, 31, 33, 5, 2, C["red"])
    if index % 5 == 2:
        px(d, 23, 23, 5, 1, C["ink"])
        px(d, 36, 23, 5, 1, C["ink"])
    return img


PALETTES = [
    ((224, 182, 146), (72, 48, 42), (90, 122, 160), (58, 68, 92), (222, 196, 120)),
    ((146, 100, 74), (36, 30, 34), (168, 87, 96), (72, 58, 70), (214, 226, 214)),
    ((242, 204, 170), (186, 132, 70), (76, 138, 124), (54, 74, 78), (238, 214, 156)),
    ((178, 126, 92), (48, 38, 36), (116, 92, 148), (66, 54, 84), (226, 214, 176)),
    ((206, 158, 124), (92, 58, 44), (72, 104, 152), (52, 64, 88), (230, 206, 142)),
    ((128, 88, 66), (32, 28, 32), (158, 112, 72), (76, 62, 58), (204, 216, 206)),
    ((236, 194, 158), (110, 74, 52), (86, 120, 88), (58, 76, 62), (236, 218, 164)),
    ((194, 144, 110), (64, 44, 40), (140, 76, 112), (72, 54, 74), (218, 208, 190)),
]


def title_background() -> Image.Image:
    img = build_room("ulis", 12)
    d = ImageDraw.Draw(img)
    shade = Image.new("RGBA", (W, H), (14, 22, 32, 158))
    img = Image.alpha_composite(img.convert("RGBA"), shade).convert("RGB")
    d = ImageDraw.Draw(img)
    # motifs lumineux discrets, uniquement décoratifs
    for i in range(26):
        x = random.randint(8, W - 8)
        y = random.randint(20, H - 20)
        px(d, x, y, 1, 1, C["gold"])
    return img


def icon(size: int) -> Image.Image:
    img = Image.new("RGB", (size, size), C["ink"])
    d = ImageDraw.Draw(img)
    s = size / 64
    def r(x, y, w, h, col):
        d.rectangle([int(x*s), int(y*s), int((x+w)*s), int((y+h)*s)], fill=col)
    r(8, 8, 48, 48, C["bordeaux"])
    r(12, 12, 40, 40, C["cream"])
    r(16, 18, 32, 4, C["ink"])
    r(20, 26, 24, 3, C["teal"])
    r(20, 33, 18, 3, C["teal"])
    r(20, 40, 21, 3, C["gold"])
    return img


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name in ("ulis", "classe", "techno", "professeurs", "regulation", "neuro", "bibliotheque"):
        save(build_room(name, 100 + len(name)), OUT / "backgrounds" / f"{name}.png")
    save(title_background(), OUT / "backgrounds" / "title.png")
    save(sprite_sheet(True, 0, ((226, 184, 148), (64, 46, 44), C["bordeaux"], (56, 62, 78), C["cream"])), OUT / "sprites" / "teacher_f.png")
    save(sprite_sheet(True, 1, ((198, 148, 116), (38, 32, 36), C["bordeaux"], (52, 58, 76), C["cream"])), OUT / "sprites" / "teacher_m.png")
    for i in range(1, 21):
        colors = PALETTES[(i - 1) % len(PALETTES)]
        save(sprite_sheet(False, i, colors), OUT / "sprites" / f"student_{i:02d}.png")
        save(portrait(i, colors), OUT / "portraits" / f"portrait_{i:02d}.png")
    for size in (192, 512):
        save(icon(size), OUT / "icons" / f"icon-{size}.png")
    manifest = {
        "format": "engagement-eleves-assets",
        "logicalSize": [W, H],
        "frameSize": [FW, FH],
        "framesPerSheet": 24,
        "rooms": ["ulis", "classe", "techno", "professeurs", "regulation", "neuro", "bibliotheque"],
        "seats": {
            "classe": [[x, y] for y in (150, 206, 262, 318) for x in (92, 224, 356, 488)],
            "ulis": [[x, y] for y in (176, 272) for x in (112, 256, 400, 544)],
            "techno": [[x, y] for y in (182, 278) for x in (128, 320, 512)],
        },
        "note": "Pixel art original généré de façon déterministe (Pillow).",
    }
    (OUT / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
    count = sum(1 for _ in OUT.rglob("*.png"))
    print(f"[art] {count} images générées dans {OUT}")


if __name__ == "__main__":
    main()
