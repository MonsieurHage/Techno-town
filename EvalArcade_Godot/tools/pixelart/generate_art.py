#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Genere tous les assets pixel art 16 bits d'EVAL'ARCADE.

Pillow uniquement, aucun asset tiers. Tout est dessiné pixel par pixel avec une
palette limitee, contours sombres, ombres portees et quelques trames de type 16 bits.
"""
from __future__ import annotations

import argparse
import math
import pathlib
import random

from PIL import Image, ImageChops, ImageDraw, ImageFilter

# ---------------------------------------------------------------------------
# Palette
# ---------------------------------------------------------------------------
OUTLINE = (10, 8, 26, 255)
NODE = (16, 14, 38, 255)
BLANC = (242, 242, 255, 255)
GRIS = (154, 154, 192, 255)
CYAN = (41, 214, 255, 255)
JAUNE = (255, 217, 61, 255)
ROSE = (255, 60, 170, 255)
VERT = (61, 220, 132, 255)
ORANGE = (255, 159, 28, 255)
VIOLET = (108, 92, 231, 255)


def rgba(rgb, a=255):
    return tuple(rgb[:3]) + (a,)


def lighten(c, t=0.18):
    return tuple(min(255, int(v + (255 - v) * t)) for v in c[:3]) + (c[3] if len(c) > 3 else 255,)


def darken(c, t=0.22):
    return tuple(max(0, int(v * (1 - t))) for v in c[:3]) + (c[3] if len(c) > 3 else 255,)


def mix(a, b, t):
    return tuple(int(a[i] * (1 - t) + b[i] * t) for i in range(3)) + (255,)


# ---------------------------------------------------------------------------
# Petites primitives
# ---------------------------------------------------------------------------
def new(w, h, fond=None):
    return Image.new("RGBA", (w, h), fond if fond else (0, 0, 0, 0))


def box(d, x, y, w, h, c):
    d.rectangle([int(x), int(y), int(x + w - 1), int(y + h - 1)], fill=c)


def contour(img, c=OUTLINE):
    """Contour d'un pixel autour de toutes les parties opaques."""
    w, h = img.size
    src = img.load()
    marques = []
    for y in range(h):
        for x in range(w):
            if src[x, y][3] < 128:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and src[nx, ny][3] < 128:
                    marques.append((nx, ny))
    out = img.load()
    for x, y in marques:
        out[x, y] = c
    return img


def ombre(img, largeur=6):
    """Ombre portee sous le personnage."""
    d = ImageDraw.Draw(img)
    w, h = img.size
    for i in range(largeur):
        a = int(70 * (1 - i / largeur))
        box(d, 6 + i, h - 3 - i // 2, w - 12 - 2 * i, 2, (0, 0, 0, a))
    return img


def gradient(w, h, haut, bas):
    img = new(w, h)
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / max(1, h - 1)
        # leger palier pour un rendu 16 bits (pas de dégradé lisse)
        t = int(t * 16) / 16
        box(d, 0, y, w, 1, mix(haut, bas, t))
    return img


def etoiles(img, n, graine, couleurs=(CYAN, JAUNE, BLANC)):
    rng = random.Random(graine)
    d = ImageDraw.Draw(img)
    w, h = img.size
    for _ in range(n):
        x, y = rng.randrange(2, w - 2), rng.randrange(2, h - 2)
        c = couleurs[rng.randrange(len(couleurs))]
        box(d, x, y, 1, 1, rgba(c, 220))
        if rng.random() < 0.18:
            box(d, x - 1, y, 1, 1, rgba(c, 110))
            box(d, x + 1, y, 1, 1, rgba(c, 110))
            box(d, x, y - 1, 1, 1, rgba(c, 110))
            box(d, x, y + 1, 1, 1, rgba(c, 110))


# ---------------------------------------------------------------------------
# Personnages
# ---------------------------------------------------------------------------
PALETTES_ELEVES = [
    {"skin": (245, 200, 160), "hair": (70, 42, 30), "shirt": (41, 214, 255), "pants": (40, 46, 96), "shoes": (24, 24, 48), "accent": (255, 217, 61), "style": 0},
    {"skin": (150, 96, 62), "hair": (26, 22, 34), "shirt": (255, 92, 150), "pants": (54, 48, 112), "shoes": (30, 28, 52), "accent": (61, 220, 132), "style": 1},
    {"skin": (205, 150, 110), "hair": (120, 62, 28), "shirt": (61, 220, 132), "pants": (36, 40, 86), "shoes": (22, 22, 44), "accent": (108, 92, 231), "style": 2},
    {"skin": (235, 188, 148), "hair": (212, 168, 70), "shirt": (255, 159, 28), "pants": (52, 44, 104), "shoes": (28, 26, 50), "accent": (41, 214, 255), "style": 3},
    {"skin": (120, 78, 52), "hair": (34, 28, 42), "shirt": (108, 92, 231), "pants": (38, 42, 90), "shoes": (24, 24, 46), "accent": (255, 217, 61), "style": 4},
    {"skin": (240, 198, 160), "hair": (96, 48, 34), "shirt": (255, 92, 150), "pants": (46, 42, 100), "shoes": (26, 24, 48), "accent": (41, 214, 255), "style": 5},
    {"skin": (170, 116, 78), "hair": (52, 34, 28), "shirt": (41, 214, 255), "pants": (34, 38, 82), "shoes": (22, 22, 42), "accent": (255, 159, 28), "style": 6},
    {"skin": (250, 214, 180), "hair": (178, 112, 52), "shirt": (61, 220, 132), "pants": (58, 48, 112), "shoes": (30, 28, 54), "accent": (108, 92, 231), "style": 7},
]


def cheveux_eleve(d, style, hx, hy, hw, pal):
    h = pal["hair"]
    hl, hd = lighten(h, 0.20), darken(h, 0.26)
    box(d, hx, hy, hw, 3, h)
    box(d, hx, hy, hw, 1, hl)
    if style in (1, 3, 5):
        box(d, hx - 1, hy + 2, 2, 6, h)
        box(d, hx + hw - 1, hy + 2, 2, 6, hd)
        box(d, hx - 1, hy + 2, 1, 5, hl)
    if style == 2:  # frises
        for x in range(hx, hx + hw, 2):
            box(d, x, hy - 1, 2, 2, hl if x % 4 == 0 else h)
    if style == 4:  # inegal / pointe
        box(d, hx, hy + 3, 3, 2, hd)
        box(d, hx + hw - 3, hy + 3, 3, 2, hd)
    if style == 6:  # bandeau
        box(d, hx, hy + 3, hw, 2, pal["accent"])


def dessiner_eleve(pal):
    img = new(24, 32)
    d = ImageDraw.Draw(img)
    ombre(img, 4)
    sk, sl, sd = pal["skin"], lighten(pal["skin"], 0.16), darken(pal["skin"], 0.22)
    sh, shl, shd = pal["shirt"], lighten(pal["shirt"], 0.20), darken(pal["shirt"], 0.26)
    pn, pnd = pal["pants"], darken(pal["pants"], 0.24)

    # chaussures et jambes
    box(d, 7, 29, 4, 2, pal["shoes"])
    box(d, 13, 29, 4, 2, pal["shoes"])
    box(d, 8, 24, 3, 5, pn)
    box(d, 13, 24, 3, 5, pnd)
    # torse
    box(d, 6, 14, 12, 10, sh)
    box(d, 6, 14, 3, 10, shl)
    box(d, 15, 14, 3, 10, shd)
    box(d, 10, 14, 4, 2, lighten(sh, 0.35))
    box(d, 6, 22, 12, 1, shd)
    # bras
    box(d, 4, 15, 2, 7, sh)
    box(d, 18, 15, 2, 7, shd)
    box(d, 4, 21, 2, 2, sk)
    box(d, 18, 21, 2, 2, sd)
    # cou et tete
    box(d, 10, 12, 4, 2, sd)
    box(d, 7, 3, 10, 10, sk)
    box(d, 7, 3, 3, 10, sl)
    box(d, 15, 3, 2, 10, sd)
    cheveux_eleve(d, pal["style"], 7, 2, 10, pal)
    # visage
    box(d, 9, 8, 2, 2, BLANC)
    box(d, 13, 8, 2, 2, BLANC)
    box(d, 10, 8, 1, 2, NODE)
    box(d, 14, 8, 1, 2, NODE)
    if pal["style"] in (2, 5):
        box(d, 8, 7, 8, 1, rgba(NODE, 210))
        box(d, 11, 8, 1, 1, rgba(NODE, 210))
    box(d, 11, 11, 3, 1, darken(sd, 0.35))
    return contour(img)


PROF_M = {
    "skin": (238, 186, 145), "hair": (52, 38, 34), "shirt": (240, 240, 255),
    "pants": (38, 44, 96), "shoes": (24, 24, 48), "accent": (108, 92, 231),
}
PROF_F = {
    "skin": (232, 176, 138), "hair": (74, 42, 40), "shirt": (255, 232, 244),
    "pants": (52, 42, 108), "shoes": (28, 26, 52), "accent": (255, 60, 170),
}


def dessiner_prof(pal, femme=False, frame=0):
    img = new(48, 64)
    d = ImageDraw.Draw(img)
    ombre(img, 8)
    sk, sl, sd = pal["skin"], lighten(pal["skin"], 0.16), darken(pal["skin"], 0.22)
    h, hl, hd = pal["hair"], lighten(pal["hair"], 0.20), darken(pal["hair"], 0.28)
    sh, shl, shd = pal["shirt"], lighten(pal["shirt"], 0.12), darken(pal["shirt"], 0.20)
    pn, pnl, pnd = pal["pants"], lighten(pal["pants"], 0.16), darken(pal["pants"], 0.26)
    ac = pal["accent"]

    # jambes / chaussures
    box(d, 17, 59, 6, 4, pal["shoes"])
    box(d, 26, 59, 6, 4, pal["shoes"])
    box(d, 18, 59, 2, 1, lighten(pal["shoes"], 0.28))
    box(d, 27, 59, 2, 1, lighten(pal["shoes"], 0.28))
    if femme:
        # jupe trapèze
        box(d, 15, 44, 18, 10, pn)
        box(d, 14, 52, 20, 3, pnd)
        box(d, 15, 44, 4, 8, pnl)
        box(d, 19, 55, 3, 5, sd)
        box(d, 27, 55, 3, 5, sd)
        box(d, 19, 59, 3, 1, pal["shoes"])
        box(d, 27, 59, 3, 1, pal["shoes"])
    else:
        box(d, 17, 44, 6, 15, pn)
        box(d, 26, 44, 6, 15, pnd)
        box(d, 17, 44, 2, 15, pnl)
        box(d, 30, 44, 2, 15, darken(pnd, 0.15))

    # torse, veste, chemise
    box(d, 14, 25, 20, 20, sh)
    box(d, 14, 25, 4, 20, shl)
    box(d, 30, 25, 4, 20, shd)
    box(d, 20, 25, 8, 20, lighten(sh, 0.05))
    box(d, 23, 25, 2, 18, ac)  # cravate / fermeture
    box(d, 22, 25, 4, 2, darken(ac, 0.25))
    box(d, 20, 43, 8, 1, shd)
    # revers de veste
    box(d, 17, 25, 3, 10, darken(sh, 0.16))
    box(d, 28, 25, 3, 10, darken(sh, 0.22))
    if femme:
        box(d, 21, 28, 6, 1, ROSE)
        box(d, 23, 29, 2, 2, ROSE)

    # bras (poses)
    if frame == 1:
        box(d, 34, 30, 4, 9, shd)
        box(d, 34, 27, 3, 3, sk)
        box(d, 10, 30, 4, 12, sh)
        box(d, 11, 42, 3, 3, sd)
    elif frame == 2:
        box(d, 10, 29, 4, 11, sh)
        box(d, 34, 29, 4, 11, shd)
        box(d, 9, 39, 3, 3, sd)
        box(d, 36, 39, 3, 3, sd)
    elif frame == 3:
        box(d, 10, 30, 4, 11, sh)
        box(d, 34, 30, 4, 11, shd)
        box(d, 11, 41, 3, 3, sd)
        box(d, 35, 41, 3, 3, sd)
        # livre
        box(d, 5, 40, 11, 8, VIOLET)
        box(d, 6, 41, 9, 6, lighten(VIOLET, 0.35))
        box(d, 10, 41, 1, 6, OUTLINE)
    else:
        box(d, 10, 29, 4, 14, sh)
        box(d, 34, 29, 4, 14, shd)
        box(d, 11, 43, 3, 3, sd)
        box(d, 35, 43, 3, 3, sd)

    # cou, tete, cheveux
    box(d, 21, 21, 6, 5, sd)
    box(d, 17, 5, 14, 17, sk)
    box(d, 17, 5, 4, 17, sl)
    box(d, 28, 5, 3, 17, sd)
    box(d, 17, 4, 14, 4, h)
    box(d, 17, 4, 14, 1, hl)
    if femme:
        box(d, 15, 6, 3, 15, h)
        box(d, 30, 6, 3, 15, hd)
        box(d, 15, 18, 2, 5, hl)
        box(d, 31, 18, 2, 5, hd)
        box(d, 13, 12, 2, 8, h)
        box(d, 33, 12, 2, 8, hd)
    else:
        box(d, 16, 5, 2, 5, h)
        box(d, 30, 5, 2, 5, hd)
        box(d, 20, 3, 8, 2, hl)

    # visage
    if frame == 3:
        box(d, 19, 13, 3, 1, NODE)
        box(d, 26, 13, 3, 1, NODE)
    else:
        box(d, 19, 12, 3, 2, BLANC)
        box(d, 26, 12, 3, 2, BLANC)
        box(d, 20, 12, 2, 2, NODE)
        box(d, 27, 12, 2, 2, NODE)
        box(d, 20, 11, 2, 1, hd)
        box(d, 27, 11, 2, 1, hd)
    box(d, 23, 14, 2, 2, darken(sl, 0.12))
    box(d, 21, 18, 6, 1, darken(sd, 0.35))
    if femme:
        box(d, 22, 19, 4, 1, (190, 70, 110, 255))
    return contour(img)


# ---------------------------------------------------------------------------
# Personnages HAUTE DEFINITION (5x)
# ---------------------------------------------------------------------------
# Les sprites HD ne sont pas de simples agrandissements : ils sont dessines sur
# une grille 5x plus fine. Chaque trait fin (1 pixel HD = 1/5 de pixel logique)
# ajoute de vrais details : iris, cils, meches, plis, coutures, accessoires.
ECHELLE_HD = 5


def hb(d, x, y, w, h, c):
    """Rectangle en coordonnees logiques, dessine sur la grille HD."""
    box(d, x * ECHELLE_HD, y * ECHELLE_HD,
        w * ECHELLE_HD, h * ECHELLE_HD, c)


def contour_hd(img, epaisseur=2):
    """Contour fin de 2 pixels HD autour de la silhouette."""
    masque = img.getchannel("A")
    dilate = masque.filter(ImageFilter.MaxFilter(epaisseur * 2 + 1))
    bande = ImageChops.subtract(dilate, masque)
    sortie = new(img.width, img.height)
    couche = new(img.width, img.height, OUTLINE)
    sortie.paste(couche, (0, 0), bande)
    sortie.paste(img, (0, 0), masque)
    return sortie


def cheveux_eleve_hd(d, style, hx, hy, hw, pal):
    h = pal["hair"]
    hl, hd = lighten(h, 0.22), darken(h, 0.30)
    hb(d, hx, hy, hw, 3, h)
    hb(d, hx, hy, hw, 1, hl)
    # meches fines, invisibles en 24x32
    for i in range(7):
        x = (hx * 5) + 3 + i * 7
        y = hy * 5 + 2 + (i % 3)
        box(d, x, y, 4, 1, hl if i % 2 == 0 else h)
    if style in (1, 3, 5):
        hb(d, hx - 1, hy + 2, 2, 6, h)
        hb(d, hx + hw - 1, hy + 2, 2, 6, hd)
        hb(d, hx - 1, hy + 2, 1, 5, hl)
        for i in range(5):
            box(d, (hx - 1) * 5 + 1, (hy + 3) * 5 + i * 5, 1, 3, hl)
    if style == 2:  # frises : boucles dessinees pixel par pixel
        for x in range(hx * 5, (hx + hw) * 5, 10):
            box(d, x, hy * 5 - 4, 4, 3, hl)
            box(d, x + 5, hy * 5 - 6, 4, 3, h)
    if style == 4:
        hb(d, hx, hy + 3, 3, 2, hd)
        hb(d, hx + hw - 3, hy + 3, 3, 2, hd)
        box(d, hx * 5 + 12, hy * 5 + 15, 2, 6, hl)
    if style == 6:
        hb(d, hx, hy + 3, hw, 2, pal["accent"])
        for x in range(hx * 5 + 2, (hx + hw) * 5, 8):
            box(d, x, (hy + 3) * 5 + 1, 3, 1, lighten(pal["accent"], 0.4))
    if style == 7:  # barrette
        box(d, (hx + 6) * 5, hy * 5 + 8, 12, 3, JAUNE)
        box(d, (hx + 6) * 5 + 2, hy * 5 + 9, 3, 1, BLANC)


def dessiner_eleve_hd(pal):
    img = new(120, 160)
    d = ImageDraw.Draw(img)
    sk, sl, sd = pal["skin"], lighten(pal["skin"], 0.16), darken(pal["skin"], 0.22)
    sh, shl, shd = pal["shirt"], lighten(pal["shirt"], 0.20), darken(pal["shirt"], 0.26)
    pn, pnd = pal["pants"], darken(pal["pants"], 0.24)
    ac = pal["accent"]

    # ombre portee, en paliers
    for i in range(20):
        a = int(70 * (1 - i / 20))
        box(d, 30 + i, 153 - i // 3, 60 - 2 * i, 2, (0, 0, 0, a))

    # silhouette de base sur la grille logique
    hb(d, 7, 29, 4, 2, pal["shoes"])
    hb(d, 13, 29, 4, 2, pal["shoes"])
    hb(d, 8, 24, 3, 5, pn)
    hb(d, 13, 24, 3, 5, pnd)
    hb(d, 6, 14, 12, 10, sh)
    hb(d, 6, 14, 3, 10, shl)
    hb(d, 15, 14, 3, 10, shd)
    hb(d, 10, 14, 4, 2, lighten(sh, 0.35))
    hb(d, 6, 22, 12, 1, shd)
    hb(d, 4, 15, 2, 7, sh)
    hb(d, 18, 15, 2, 7, shd)
    hb(d, 4, 21, 2, 2, sk)
    hb(d, 18, 21, 2, 2, sd)
    hb(d, 10, 12, 4, 2, sd)
    hb(d, 7, 3, 10, 10, sk)
    hb(d, 7, 3, 3, 10, sl)
    hb(d, 15, 3, 2, 10, sd)
    cheveux_eleve_hd(d, pal["style"], 7, 2, 10, pal)

    # --- details fins (grille HD) ---
    # yeux : blanc, iris, pupille, reflets, cils et sourcils
    for cx in (50, 70):
        box(d, cx - 6, 40, 12, 10, BLANC)
        box(d, cx - 4, 42, 8, 8, darken((70, 50, 40), 0.1))
        box(d, cx - 2, 44, 4, 6, (12, 10, 24, 255))
        box(d, cx - 2, 44, 2, 2, BLANC)
        box(d, cx - 7, 39, 13, 1, darken(pal["hair"], 0.3))
        box(d, cx + 5, 40, 2, 1, NODE)
    box(d, 58, 49, 2, 4, sd)                       # ombre du nez
    box(d, 55, 57, 10, 1, darken(sd, 0.38))        # bouche
    box(d, 57, 58, 6, 1, lighten(sd, 0.08))
    box(d, 43, 53, 4, 2, rgba(ROSE, 70))           # joues
    box(d, 73, 53, 4, 2, rgba(ROSE, 70))
    if pal["style"] in (2, 5):                     # lunettes
        for cx in (50, 70):
            box(d, cx - 8, 38, 16, 1, NODE)
            box(d, cx - 8, 50, 16, 1, NODE)
            box(d, cx - 8, 38, 1, 13, NODE)
            box(d, cx + 7, 38, 1, 13, NODE)
        box(d, 58, 43, 4, 1, NODE)

    # col, plis de tissu, boutons, poche
    box(d, 42, 70, 36, 5, lighten(sh, 0.30))
    box(d, 45, 70, 1, 20, shd)
    box(d, 74, 70, 1, 20, shd)
    box(d, 58, 82, 4, 4, ac)
    box(d, 58, 94, 4, 4, darken(ac, 0.2))
    box(d, 66, 92, 14, 12, darken(sh, 0.10))
    box(d, 67, 93, 12, 1, shl)
    for x in (34, 83):
        box(d, x, 78, 1, 18, shd)
    # coutures et plis des jambes, semelles et lacets
    box(d, 42, 122, 2, 24, pnd)
    box(d, 68, 122, 2, 24, lighten(pn, 0.12))
    box(d, 35, 150, 20, 2, darken(pal["shoes"], 0.4))
    box(d, 65, 150, 20, 2, darken(pal["shoes"], 0.4))
    for x in (38, 41, 67, 70):
        box(d, x, 146, 3, 1, lighten(pal["shoes"], 0.35))
    return contour_hd(img)


def cheveux_prof_hd(d, femme, pal):
    h = pal["hair"]
    hl, hd = lighten(h, 0.24), darken(h, 0.32)
    if femme:
        hb(d, 15, 6, 3, 15, h)
        hb(d, 30, 6, 3, 15, hd)
        hb(d, 15, 18, 2, 5, hl)
        hb(d, 31, 18, 2, 5, hd)
        hb(d, 13, 12, 2, 8, h)
        hb(d, 33, 12, 2, 8, hd)
    else:
        hb(d, 16, 5, 2, 5, h)
        hb(d, 30, 5, 2, 5, hd)
        hb(d, 20, 3, 8, 2, hl)
    hb(d, 17, 4, 14, 4, h)
    hb(d, 17, 4, 14, 1, hl)
    # meches : traits fins sur le dessus et les cotes
    for i in range(11):
        x = 88 + i * 9
        y = 22 + (i % 4) * 2
        box(d, x, y, 5, 1, hl if i % 3 else h)
    if femme:
        for i in range(8):
            y = 40 + i * 11
            box(d, 77 + (i % 2) * 2, y, 1, 7, hl)
            box(d, 158 - (i % 2) * 2, y + 4, 1, 7, hd)


def dessiner_prof_hd(pal, femme=False, frame=0):
    img = new(240, 320)
    d = ImageDraw.Draw(img)
    sk, sl, sd = pal["skin"], lighten(pal["skin"], 0.16), darken(pal["skin"], 0.22)
    h, hl, hd = pal["hair"], lighten(pal["hair"], 0.22), darken(pal["hair"], 0.30)
    sh, shl, shd = pal["shirt"], lighten(pal["shirt"], 0.12), darken(pal["shirt"], 0.20)
    pn, pnl, pnd = pal["pants"], lighten(pal["pants"], 0.16), darken(pal["pants"], 0.26)
    ac = pal["accent"]

    for i in range(40):
        a = int(70 * (1 - i / 40))
        box(d, 30 + i, 313 - i // 3, 180 - 2 * i, 2, (0, 0, 0, a))

    # silhouette
    hb(d, 17, 59, 6, 4, pal["shoes"])
    hb(d, 26, 59, 6, 4, pal["shoes"])
    if femme:
        hb(d, 15, 44, 18, 10, pn)
        hb(d, 14, 52, 20, 3, pnd)
        hb(d, 15, 44, 4, 8, pnl)
        hb(d, 19, 55, 3, 5, sd)
        hb(d, 27, 55, 3, 5, sd)
    else:
        hb(d, 17, 44, 6, 15, pn)
        hb(d, 26, 44, 6, 15, pnd)
        hb(d, 17, 44, 2, 15, pnl)
        hb(d, 30, 44, 2, 15, darken(pnd, 0.15))
    hb(d, 14, 25, 20, 20, sh)
    hb(d, 14, 25, 4, 20, shl)
    hb(d, 30, 25, 4, 20, shd)
    hb(d, 20, 25, 8, 20, lighten(sh, 0.05))
    hb(d, 23, 25, 2, 18, ac)
    hb(d, 22, 25, 4, 2, darken(ac, 0.25))
    hb(d, 20, 43, 8, 1, shd)
    hb(d, 17, 25, 3, 10, darken(sh, 0.16))
    hb(d, 28, 25, 3, 10, darken(sh, 0.22))
    if femme:
        hb(d, 21, 28, 6, 1, ROSE)
        hb(d, 23, 29, 2, 2, ROSE)

    # bras selon la pose
    if frame == 1:
        hb(d, 34, 30, 4, 9, shd)
        hb(d, 34, 27, 3, 3, sk)
        hb(d, 10, 30, 4, 12, sh)
        hb(d, 11, 42, 3, 3, sd)
    elif frame == 2:
        hb(d, 10, 29, 4, 11, sh)
        hb(d, 34, 29, 4, 11, shd)
        hb(d, 9, 39, 3, 3, sd)
        hb(d, 36, 39, 3, 3, sd)
    elif frame == 3:
        hb(d, 10, 30, 4, 11, sh)
        hb(d, 34, 30, 4, 11, shd)
        hb(d, 11, 41, 3, 3, sd)
        hb(d, 35, 41, 3, 3, sd)
        hb(d, 5, 40, 11, 8, VIOLET)
        hb(d, 6, 41, 9, 6, lighten(VIOLET, 0.35))
        hb(d, 10, 41, 1, 6, OUTLINE)
    elif frame == 4:  # nouvelle pose : bras leve, pointeur
        hb(d, 10, 30, 4, 11, sh)
        hb(d, 11, 41, 3, 3, sd)
        hb(d, 34, 22, 4, 18, shd)
        hb(d, 35, 18, 3, 4, sk)
        for t in range(90):
            x = 180 + int(35 * t / 90)
            y = 95 - t
            box(d, x, y, 2, 2, JAUNE if t % 12 > 2 else ORANGE)
    else:
        hb(d, 10, 29, 4, 14, sh)
        hb(d, 34, 29, 4, 14, shd)
        hb(d, 11, 43, 3, 3, sd)
        hb(d, 35, 43, 3, 3, sd)

    # cou, tete, cheveux
    hb(d, 21, 21, 6, 5, sd)
    hb(d, 17, 5, 14, 17, sk)
    hb(d, 17, 5, 4, 17, sl)
    hb(d, 28, 5, 3, 17, sd)
    cheveux_prof_hd(d, femme, pal)

    # --- details fins (grille HD) ---
    for cx in (103, 134):                   # yeux
        box(d, cx - 9, 60, 18, 9, BLANC)
        box(d, cx - 6, 61, 12, 8, (72, 52, 42, 255))
        box(d, cx - 3, 62, 6, 7, (12, 10, 24, 255))
        box(d, cx - 3, 62, 3, 3, BLANC)
        box(d, cx - 10, 58, 19, 1, hd)
        if femme:
            box(d, cx + 7, 60, 3, 1, NODE)
            box(d, cx + 8, 61, 2, 1, NODE)
    box(d, 119, 70, 2, 6, sd)               # nez
    box(d, 113, 85, 14, 2, darken(sd, 0.38))
    box(d, 116, 87, 8, 1, lighten(sd, 0.10))
    if femme:
        box(d, 108, 82, 4, 1, rgba(ROSE, 90))
        box(d, 128, 82, 4, 1, rgba(ROSE, 90))
        box(d, 116, 92, 10, 1, (190, 70, 110, 255))
    # rides du sourire et sourcils
    box(d, 92, 74, 3, 1, rgba(sd, 140))
    box(d, 145, 74, 3, 1, rgba(sd, 140))
    # coutures de veste, revers, boutons, poche, montre
    for x in (88, 148):
        box(d, x, 130, 1, 42, rgba(shd, 180))
        for y in range(132, 170, 8):
            box(d, x, y, 1, 2, rgba(BLANC, 90))
    box(d, 108, 132, 3, 3, darken(ac, 0.25))
    box(d, 108, 150, 3, 3, darken(ac, 0.25))
    box(d, 126, 150, 14, 12, darken(sh, 0.10))
    box(d, 127, 151, 12, 1, shl)
    box(d, 48, 154, 10, 2, GRIS)
    box(d, 50, 158, 6, 3, CYAN)
    if femme:
        hb(d, 21, 28, 6, 1, ROSE)
        hb(d, 23, 29, 2, 2, ROSE)
    # plis de la jupe ou du pantalon, semelles, lacets
    if femme:
        for x in (78, 96, 114, 132):
            box(d, x, 226, 2, 38, pnd)
        box(d, 95, 298, 16, 2, darken(pal["shoes"], 0.4))
        box(d, 135, 298, 16, 2, darken(pal["shoes"], 0.4))
    else:
        box(d, 90, 226, 2, 70, pnd)
        box(d, 132, 226, 2, 70, pnl)
        box(d, 85, 298, 30, 2, darken(pal["shoes"], 0.4))
        box(d, 130, 298, 30, 2, darken(pal["shoes"], 0.4))
        for x in (88, 92, 133, 137):
            box(d, x, 293, 4, 1, lighten(pal["shoes"], 0.35))
    # livre : pages, tranche, embleme
    if frame == 3:
        box(d, 28, 202, 54, 38, OUTLINE)
        box(d, 31, 205, 48, 32, lighten(VIOLET, 0.35))
        box(d, 50, 205, 2, 32, OUTLINE)
        for y in (210, 216, 222, 228):
            box(d, 34, y, 13, 1, rgba(BLANC, 150))
            box(d, 54, y, 21, 1, rgba(BLANC, 150))
    return contour_hd(img)


# ---------------------------------------------------------------------------
# Textures UI en nine-patch
# ---------------------------------------------------------------------------
def texture_panneau(chemin, bord, fond, clair, sombre, taille=32, marge=7, bouton=False):
    img = new(taille, taille)
    d = ImageDraw.Draw(img)
    box(d, 0, 0, taille, taille, bord)
    box(d, 1, 1, taille - 2, taille - 2, fond)
    # biseau
    box(d, 2, 2, taille - 4, 1, clair)
    box(d, 2, 2, 1, taille - 4, clair)
    box(d, 3, taille - 3, taille - 6, 1, sombre)
    box(d, taille - 3, 3, 1, taille - 6, sombre)
    # coins renforces
    for x, y in ((0, 0), (taille - 2, 0), (0, taille - 2), (taille - 2, taille - 2)):
        box(d, x, y, 2, 2, lighten(bord, 0.35))
    if not bouton:
        box(d, 5, 5, 2, 2, rgba(clair, 130))
        box(d, taille - 7, taille - 7, 2, 2, rgba(sombre, 160))
        # petites encoches décoratives
        box(d, 4, marge, 1, taille - 2 * marge, rgba(sombre, 90))
        box(d, taille - 5, marge, 1, taille - 2 * marge, rgba(sombre, 90))
    img.save(chemin)
    return marge


VARIANTES_UI = {
    "violet": (VIOLET, (27, 27, 58, 255)),
    "cyan": (CYAN, (22, 22, 54, 255)),
    "vert": (VERT, (16, 53, 47, 255)),
    "rose": (ROSE, (27, 27, 63, 255)),
    "jaune": (JAUNE, (53, 53, 122, 255)),
}


def generer_ui(repertoire):
    repertoire.mkdir(parents=True, exist_ok=True)
    for nom, (bord, fond) in VARIANTES_UI.items():
        texture_panneau(repertoire / f"panel_{nom}.png", bord, fond,
                        lighten(bord, 0.45), darken(bord, 0.45))
        texture_panneau(repertoire / f"button_{nom}.png", bord,
                        lighten(fond, 0.12), lighten(bord, 0.55), darken(bord, 0.4),
                        taille=24, marge=6, bouton=True)
    texture_panneau(repertoire / "button_pressed.png", BLANC, CYAN,
                    lighten(CYAN, 0.5), darken(CYAN, 0.4), taille=24, marge=6, bouton=True)

    # ---- icones 12x12 ----
    icones = repertoire / "icons"
    icones.mkdir(parents=True, exist_ok=True)

    im = new(12, 12)
    d = ImageDraw.Draw(im)
    for x, y, s in ((6, 1, 2), (2, 5, 2), (10, 5, 2), (4, 9, 2), (8, 9, 2)):
        box(d, x, y, s, s, JAUNE)
    box(d, 5, 4, 2, 2, lighten(JAUNE, 0.4))
    im.save(icones / "star.png")

    im = new(12, 12)
    d = ImageDraw.Draw(im)
    for x in range(1, 11):
        for y in range(1, 11):
            r2 = (x - 5.5) ** 2 + (y - 5.5) ** 2
            if 15 < r2 < 25:
                box(d, x, y, 1, 1, CYAN)
    box(d, 5, 2, 1, 4, BLANC)
    box(d, 6, 5, 3, 1, BLANC)
    im.save(icones / "clock.png")

    im = new(12, 12)
    d = ImageDraw.Draw(im)
    box(d, 1, 2, 10, 8, ROSE)
    box(d, 2, 3, 8, 6, lighten(ROSE, 0.25))
    box(d, 5, 2, 2, 8, OUTLINE)
    for y in (4, 6):
        box(d, 2, y, 3, 1, rgba(OUTLINE, 140))
        box(d, 7, y, 3, 1, rgba(OUTLINE, 140))
    im.save(icones / "book.png")

    im = new(12, 12)
    d = ImageDraw.Draw(im)
    box(d, 1, 5, 3, 3, VERT)
    box(d, 3, 7, 3, 3, VERT)
    box(d, 5, 3, 3, 3, VERT)
    box(d, 7, 1, 4, 4, VERT)
    box(d, 10, 0, 2, 2, lighten(VERT, 0.5))
    im.save(icones / "check.png")

    im = new(12, 12)
    d = ImageDraw.Draw(im)
    for i in range(5):
        box(d, 2 + i, 2 + i, 2, 2, ROSE)
        box(d, 8 - i, 2 + i, 2, 2, ROSE)
    im.save(icones / "cross.png")

    im = new(12, 12)
    d = ImageDraw.Draw(im)
    box(d, 2, 2, 8, 8, GRIS)
    box(d, 3, 3, 6, 6, NODE)
    box(d, 5, 1, 2, 2, GRIS)
    box(d, 1, 5, 2, 2, GRIS)
    im.save(icones / "gear.png")


# ---------------------------------------------------------------------------
# Decors
# ---------------------------------------------------------------------------
def fond_papier(w, h, base, accent, graine):
    img = gradient(w, h, base, darken(base, 0.20))
    d = ImageDraw.Draw(img)
    # trame de fond tres discrète
    for y in range(0, h, 4):
        for x in range((y // 4) % 2 * 4, w, 8):
            box(d, x, y, 1, 1, rgba(accent, 22))
    etoiles(img, w * h // 900, graine)
    return img


def tableau_noir(img, x, y, w, h, texte_streaks=7):
    d = ImageDraw.Draw(img)
    box(d, x - 3, y - 3, w + 6, h + 6, (120, 82, 48, 255))
    box(d, x - 2, y - 2, w + 4, h + 4, (74, 48, 30, 255))
    box(d, x, y, w, h, (18, 46, 40, 255))
    box(d, x, y, w, 1, (36, 80, 68, 255))
    box(d, x, y, 1, h, (36, 80, 68, 255))
    rng = random.Random(19)
    for i in range(texte_streaks):
        sy = y + 8 + i * (h - 16) // max(1, texte_streaks - 1)
        sx = x + 8 + rng.randrange(0, 14)
        long = rng.randrange(max(8, w // 5), max(12, w // 2))
        box(d, sx, sy, min(long, w - 12), 1, rgba(BLANC, 130))
        if rng.random() < 0.5:
            box(d, sx + 4, sy + 2, max(4, long // 3), 1, rgba(CYAN, 120))
    box(d, x + w - 16, y + h - 10, 12, 2, rgba(JAUNE, 180))
    box(d, x + w - 14, y + h - 12, 2, 6, rgba(JAUNE, 180))


def fenetre(img, x, y, w, h):
    d = ImageDraw.Draw(img)
    box(d, x - 2, y - 2, w + 4, h + 4, (92, 66, 44, 255))
    box(d, x, y, w, h, (38, 60, 34, 255))
    # ciel
    for yy in range(2, h - 2):
        t = yy / h
        c = mix((80, 168, 235), (178, 226, 250), t)
        box(d, x + 2, y + yy, w - 4, 1, c)
    box(d, x + w - 12, y + 5, 6, 6, JAUNE)
    for cx, cy in ((x + 7, y + 9), (x + w - 20, y + 16)):
        box(d, cx, cy, 8, 2, rgba(BLANC, 210))
        box(d, cx + 2, cy - 2, 5, 2, rgba(BLANC, 210))
    # croisée
    box(d, x + w // 2 - 1, y, 2, h, (92, 66, 44, 255))
    box(d, x, y + h // 2 - 1, w, 2, (92, 66, 44, 255))
    box(d, x - 3, y + h, w + 6, 3, (150, 110, 70, 255))


def plante(img, x, y):
    d = ImageDraw.Draw(img)
    box(d, x + 2, y, 8, 7, (150, 84, 52, 255))
    box(d, x + 1, y, 10, 2, (196, 120, 72, 255))
    box(d, x + 5, y - 10, 2, 10, (34, 140, 78, 255))
    for dx, dy in ((-4, -10), (3, -13), (-2, -16)):
        box(d, x + 5 + dx, y + dy, 4, 2, VERT)
        box(d, x + 6 + dx, y + dy - 2, 3, 2, lighten(VERT, 0.25))


def guirlande(img, w):
    d = ImageDraw.Draw(img)
    cols = (CYAN, JAUNE, ROSE, VERT, VIOLET)
    for i in range(0, w, 28):
        c = cols[(i // 28) % len(cols)]
        y = 4 + int(3 * math.sin(i * 0.05))
        box(d, i + 4, y, 8, 6, c)
        box(d, i + 5, y, 6, 2, lighten(c, 0.35))
        box(d, i + 6, y + 6, 4, 2, darken(c, 0.3))


def generer_fonds(repertoire):
    repertoire.mkdir(parents=True, exist_ok=True)

    # --- titre ---
    img = fond_papier(640, 360, (13, 13, 32), VIOLET, 1337)
    guirlande(img, 640)
    d = ImageDraw.Draw(img)
    # etagere de livres en bas
    for x in range(16, 150, 14):
        c = (CYAN, JAUNE, ROSE, VERT, VIOLET)[(x // 14) % 5]
        box(d, x, 330 - (x % 3) * 3, 11, 26 + (x % 3) * 3, c)
        box(d, x + 1, 332 - (x % 3) * 3, 9, 2, lighten(c, 0.4))
    tableau_noir(img, 470, 250, 148, 82, 4)
    plante(img, 604, 320)
    img.save(repertoire / "title.png")

    # --- selection ---
    img = fond_papier(640, 360, (18, 18, 48), CYAN, 2024)
    d = ImageDraw.Draw(img)
    fenetre(img, 470, 44, 140, 96)
    tableau_noir(img, 34, 44, 250, 110, 6)
    box(d, 0, 286, 640, 74, (26, 22, 56, 255))
    for y in range(288, 360, 12):
        box(d, 0, y, 640, 1, rgba((90, 70, 140), 80))
    plante(img, 592, 306)
    img.save(repertoire / "selection.png")

    # --- salle de classe (panneau 248x216) ---
    img = fond_papier(244, 212, (20, 20, 52), VIOLET, 77)
    d = ImageDraw.Draw(img)
    fenetre(img, 192, 18, 42, 44)
    tableau_noir(img, 10, 12, 168, 42, 3)
    box(d, 0, 182, 244, 30, (40, 30, 62, 255))
    for y in range(184, 212, 6):
        box(d, 0, y, 244, 1, rgba((140, 100, 170), 55))
    box(d, 0, 180, 244, 2, (96, 70, 130, 255))
    img.save(repertoire / "classroom.png")

    # --- fond sobre pour bilan / sources ---
    img = fond_papier(640, 360, (11, 11, 28), VIOLET, 9090)
    d = ImageDraw.Draw(img)
    for x in range(0, 640, 32):
        box(d, x, 0, 1, 360, rgba(VIOLET, 26))
    for y in range(0, 360, 32):
        box(d, 0, y, 640, 1, rgba(VIOLET, 26))
    guirlande(img, 640)
    img.save(repertoire / "grid.png")


# ---------------------------------------------------------------------------
# Point d'entree
# ---------------------------------------------------------------------------
def main():
    ap = argparse.ArgumentParser(description="Genere les assets pixel art d'EVAL'ARCADE")
    ap.add_argument("--out", default="assets", help="dossier racine des assets")
    args = ap.parse_args()
    racine = pathlib.Path(args.out)

    sprites = racine / "sprites"
    sprites.mkdir(parents=True, exist_ok=True)
    fonds = racine / "backgrounds"
    ui = racine / "ui"

    for i, pal in enumerate(PALETTES_ELEVES):
        dessiner_eleve(pal).save(sprites / f"student_{i}.png")
        dessiner_eleve_hd(pal).save(sprites / f"student_hd_{i}.png")
    for i in range(5):
        dessiner_prof(PROF_M, False, i).save(sprites / f"teacher_m_{i}.png")
        dessiner_prof(PROF_F, True, i).save(sprites / f"teacher_f_{i}.png")
        dessiner_prof_hd(PROF_M, False, i).save(sprites / f"teacher_m_hd_{i}.png")
        dessiner_prof_hd(PROF_F, True, i).save(sprites / f"teacher_f_hd_{i}.png")

    # Passe ultra HD : grille 10x et portraits recadres affiches a l'echelle 1.
    from generate_uhd import generer as generer_uhd
    generer_uhd(sprites)
    print(f"Sprites : 8 eleves + 8 HD + 8 UHD + 10 poses + 10 HD + 10 UHD "
          f"+ 18 portraits -> {sprites}")

    generer_ui(ui)
    print(f"UI : 11 textures + 6 icones -> {ui}")

    generer_fonds(fonds)
    print(f"Decors : title, selection, classroom, grid -> {fonds}")


if __name__ == "__main__":
    main()
