#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Passe ULTRA HD (grille 10x) pour EVAL'ARCADE.

Les sprites 5x dessines par generate_art.py sont agrandis par un facteur entier
(2), puis enrichis avec des details d'un pixel sur la grille 10x : micro-ombrage,
reflets supplementaires dans les yeux, meches de cheveux, trame de tissu, coutures
et semelles. Les portraits sont recadres pour afficher ces details a l'echelle 1.
"""
from __future__ import annotations

import pathlib

from PIL import Image

from generate_art import PALETTES_ELEVES, PROF_F, PROF_M, darken, lighten

FACTEUR = 2  # 5x -> 10x
BLANC = (242, 242, 255, 255)
CYAN = (41, 214, 255, 255)
NODE = (16, 14, 38, 255)


def _proche(rgb, ref, tol=70):
    return all(abs(rgb[i] - ref[i]) <= tol for i in range(3))


def _opaque(img, x, y):
    return 0 <= x < img.width and 0 <= y < img.height and img.getpixel((x, y))[3] >= 200


def _point(img, x, y, couleur, refs=None, tol=70):
    if not _opaque(img, x, y):
        return
    if refs is not None:
        rgb = img.getpixel((x, y))[:3]
        if not any(_proche(rgb, r, tol) for r in refs):
            return
    img.putpixel((x, y), couleur)


def _micro_ombrage(img):
    """Ajoute un palier de 1 pixel sur les aplats 2x2 de la grille 5x."""
    src = img.load()
    out = img.copy()
    dst = out.load()
    for by in range(img.height // FACTEUR):
        for bx in range(img.width // FACTEUR):
            x, y = bx * FACTEUR, by * FACTEUR
            pixels = [src[x + i % FACTEUR, y + i // FACTEUR] for i in range(FACTEUR * FACTEUR)]
            if any(p[3] < 200 for p in pixels):
                continue
            couleurs = {p[:3] for p in pixels}
            if len(couleurs) != 1:
                continue
            rgb = couleurs.pop()
            if sum(rgb) < 135:  # contours et ombres : on ne les bruite pas
                continue
            if (bx * 3 + by * 5) % 7 == 0:
                dst[x, y] = lighten(rgb, 0.11)
            elif (bx * 5 + by * 2) % 11 == 0:
                dst[x + 1, y + 1] = darken(rgb, 0.11)
    return out


def _details_yeux(img, yeux_hd, y_hd, cheveux, femme=False):
    cheveux_fonce = darken(cheveux, 0.35)
    for cx_hd in yeux_hd:
        cx = cx_hd * FACTEUR
        y = y_hd * FACTEUR
        # reflet principal et reflet secondaire, tous deux d'un seul pixel 10x
        _point(img, cx - 8, y + 8, BLANC)
        _point(img, cx - 4, y + 14, CYAN, tol=40)
        _point(img, cx + 8, y + 10, lighten(cheveux_fonce, 0.30), [cheveux_fonce], 50)
        # cils superieurs, un pixel par pointe
        for k in range(4):
            _point(img, cx - 15 + k, y - 2 + k, cheveux_fonce, tol=70)
        if femme:
            _point(img, cx + 13, y + 2, NODE)
            _point(img, cx + 14, y + 5, NODE)


def _details_cheveux_prof(img, cheveux, femme):
    clair = lighten(cheveux, 0.42)
    refs = [cheveux, lighten(cheveux, 0.22), darken(cheveux, 0.30)]
    for i in range(46):
        x = 170 + (i * 17) % 140
        y = 40 + (i % 7) * 3
        _point(img, x, y, clair, refs)
    if femme:
        for i in range(30):
            y = 120 + i * 7
            x = 132 + (i % 3) * 3
            _point(img, x, y, clair, refs)
            _point(img, 330 - (i % 3) * 3, y + 3, darken(cheveux, 0.38), refs)


def _details_cheveux_eleve(img, cheveux):
    clair = lighten(cheveux, 0.40)
    refs = [cheveux, lighten(cheveux, 0.22), darken(cheveux, 0.30)]
    for i in range(26):
        x = 72 + (i * 11) % 96
        y = 22 + (i % 6) * 2
        _point(img, x, y, clair, refs)


def _trame_tissu(img, couleur, boite, pas=6):
    refs = [couleur, lighten(couleur, 0.12), darken(couleur, 0.20)]
    x0, y0, x1, y1 = boite
    for y in range(y0, y1, pas):
        for x in range(x0, x1, pas):
            if (x // pas + y // pas) % 2:
                _point(img, x, y, lighten(couleur, 0.16), refs)
            else:
                _point(img, x + 2, y + 2, darken(couleur, 0.18), refs)


def _details_prof(img, pal, femme, frame):
    _details_yeux(img, (103, 134), 60, pal["hair"], femme)
    _details_cheveux_prof(img, pal["hair"], femme)
    _trame_tissu(img, pal["shirt"], (140, 250, 340, 450))
    _trame_tissu(img, pal["pants"], (150, 450, 310, 600), 7)
    # coutures de la veste et semelles, un pixel sur la grille 10x
    couture = lighten(pal["shirt"], 0.28)
    for x in (178, 300):
        for y in range(260, 430, 9):
            _point(img, x, y, couture, tol=65)
    semelle = darken(pal["shoes"], 0.45)
    for x in range(170, 240, 6):
        _point(img, x, 598, semelle, tol=60)
    for x in range(260, 330, 6):
        _point(img, x, 598, semelle, tol=60)
    if frame == 3:  # livre : lignes de page plus fines
        for y in range(410, 470, 6):
            _point(img, 68, y, BLANC, tol=70)
            _point(img, 108, y, BLANC, tol=70)


def _details_eleve(img, pal):
    _details_yeux(img, (50, 70), 40, pal["hair"])
    _details_cheveux_eleve(img, pal["hair"])
    _trame_tissu(img, pal["shirt"], (62, 142, 180, 240), 5)
    _trame_tissu(img, pal["pants"], (80, 242, 160, 300), 6)
    for x in range(70, 110, 5):
        _point(img, x, 300, darken(pal["shoes"], 0.42), tol=60)
    for x in range(130, 170, 5):
        _point(img, x, 300, darken(pal["shoes"], 0.42), tol=60)


def _enrichir(source, est_prof, pal, femme=False, frame=0):
    img = source.resize((source.width * FACTEUR, source.height * FACTEUR), Image.Resampling.NEAREST)
    img = _micro_ombrage(img)
    if est_prof:
        _details_prof(img, pal, femme, frame)
    else:
        _details_eleve(img, pal)
    return img


def generer(dossier_sprites):
    """Genere les sprites 10x et les portraits recadres dans dossier_sprites."""
    dossier = pathlib.Path(dossier_sprites)

    for i, pal in enumerate(PALETTES_ELEVES):
        source = Image.open(dossier / f"student_hd_{i}.png").convert("RGBA")
        uhd = _enrichir(source, False, pal)
        uhd.save(dossier / f"student_uhd_{i}.png")
        uhd.crop((60, 0, 180, 160)).save(dossier / f"student_portrait_{i}.png")

    for i in range(5):
        for prefixe, pal, femme in (("teacher_m", PROF_M, False), ("teacher_f", PROF_F, True)):
            source = Image.open(dossier / f"{prefixe}_hd_{i}.png").convert("RGBA")
            uhd = _enrichir(source, True, pal, femme, i)
            uhd.save(dossier / f"{prefixe}_uhd_{i}.png")
            portrait = uhd.crop((90, 0, 390, 320))  # 300x320, tete et torse
            portrait.save(dossier / f"{prefixe}_portrait_{i}.png")


if __name__ == "__main__":
    import sys

    generer(pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else pathlib.Path("assets/sprites"))
