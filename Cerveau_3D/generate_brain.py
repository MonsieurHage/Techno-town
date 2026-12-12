# -*- coding: utf-8 -*-
"""
Genere un cerveau humain didactique en taille reelle, decoupe en 10 pieces
qui s'emboitent (interfaces ondulees + tenons).

Repere (mm) : X = gauche/droite, Y = avant(<0)/arriere(>0), Z = bas/haut.
Adulte : ~170 x 145 x 125 mm, volume du cervelet et du tronc inclus.

Sortie : dossier STL/ (10 fichiers + modele complet) et manifeste.json
"""
import json
import os
import time

import numpy as np
from skimage.measure import marching_cubes
import trimesh

BASE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(BASE, "STL")
os.makedirs(OUT, exist_ok=True)

DX = 1.0                      # pas de maillage (mm)
CLEARANCE = 0.12              # jeu de 0,24 mm entre les pieces (impression)
# Mise a l'echelle reelle (adulte) : 146x185x164 mm -> ~140x167x157 mm
SCALE = np.array([0.96, 0.90, 0.96], dtype=np.float32)

xs = np.arange(-88.0, 88.0 + DX, DX, dtype=np.float32)
ys = np.arange(-105.0, 105.0 + DX, DX, dtype=np.float32)
zs = np.arange(-118.0, 72.0 + DX, DX, dtype=np.float32)
X, Y, Z = np.meshgrid(xs, ys, zs, indexing="ij")


def g2(a, b, ca, cb, sigma):
    """Bosse gaussienne 2D : sert de tenon mecanique sur une interface."""
    return np.exp(-(((a - ca) ** 2 + (b - cb) ** 2) / (2.0 * sigma * sigma))).astype(np.float32)


def ell(cx, cy, cz, rx, ry, rz):
    return np.sqrt(((X - cx) / rx) ** 2 + ((Y - cy) / ry) ** 2 + ((Z - cz) / rz) ** 2)


print("Calcul des champs implicites ...", flush=True)
t0 = time.time()

# ---------- Info GENERAL ----------
brain_norm = np.minimum.reduce([
    ell(0.0, 0.0, 5.0, 68.0, 82.0, 52.0),      # massive cerebral
    ell(42.0, -5.0, -22.0, 30.0, 52.0, 30.0),  # lobe temporal droit
    ell(-42.0, -5.0, -22.0, 30.0, 52.0, 30.0), # lobe temporal gauche
    ell(0.0, 55.0, 0.0, 60.0, 45.0, 45.0),     # pole occipital
])
gyri = (
    1.3 * np.sin(0.52 * X + 0.23 * Y) * np.sin(0.47 * Y - 0.31 * Z)
    + 1.0 * np.sin(0.79 * Y + 0.41 * Z) * np.cos(0.63 * X + 0.17 * Z)
    + 0.7 * np.cos(0.95 * Z - 0.35 * X) * np.sin(0.86 * Y + 0.22 * X)
    + 0.4 * np.sin(1.40 * X + 0.80 * Z) * np.cos(1.20 * Y - 0.50 * Z)
).astype(np.float32)
brain = ((brain_norm - 1.0) * 55.0 - gyri).astype(np.float32)
del brain_norm, gyri

# ---------- CERVELET ----------
cb_norm = ell(0.0, 55.0, -45.0, 48.0, 32.0, 26.0)
folia = (
    1.0 * np.sin(2.0 * np.pi * Z / 5.0 + 0.25 * np.sin(X / 12.0))
    + 0.6 * np.sin(2.0 * np.pi * X / 8.0)
    + 0.4 * np.sin(2.0 * np.pi * Y / 11.0)
).astype(np.float32)
cerebellum = ((cb_norm - 1.0) * 30.0 - folia).astype(np.float32)
del cb_norm, folia

# ---------- TRONC CEREBRAL ----------
y_bs = 12.0 + 0.12 * (-35.0 - Z)
r_bs = np.maximum(12.0 - 0.04 * (-35.0 - Z), 8.5).astype(np.float32)
d_bs = np.sqrt(X ** 2 + (Y - y_bs) ** 2)
w_bs_top = 1.2 * np.sin(2.0 * np.pi * X / 30.0) + 0.8 * np.sin(2.0 * np.pi * Y / 28.0)
brainstem = np.maximum.reduce([
    d_bs - r_bs,                       # cylindre conique
    Z - (-38.0 + w_bs_top),            # coupe superieure ondulee
    -105.0 - Z,                        # base
]).astype(np.float32)
del y_bs, w_bs_top

# ---------- INTERFACES ----------
w_mid = (
    1.2 * np.sin(2.0 * np.pi * Y / 55.0)
    + 0.8 * np.sin(2.0 * np.pi * Z / 47.0 + 0.7)
    + 3.0 * g2(Y, Z, -35.0, 5.0, 9.0)
    + 2.8 * g2(Y, Z, 25.0, -15.0, 8.0)
).astype(np.float32)                                    # fissure longitudinale

yc = (
    -12.0 + 0.22 * Z + 3.0 * np.sign(X)
    + 1.8 * np.sin(2.0 * np.pi * X / 45.0 + 0.5)
    + 1.2 * np.sin(2.0 * np.pi * Z / 40.0)
    + 2.5 * (g2(X, Z, 35.0, 20.0, 9.0) + g2(X, Z, -35.0, 18.0, 9.0))
).astype(np.float32)                                    # sillon central

zl = (
    -18.0 + 0.05 * Y
    + 2.0 * np.sin(2.0 * np.pi * X / 50.0)
    + 1.2 * np.sin(2.0 * np.pi * Y / 60.0 + 1.0)
    + 2.5 * (g2(X, Y, 45.0, -15.0, 9.0) + g2(X, Y, -45.0, -10.0, 9.0))
).astype(np.float32)                                    # sillon lateral

yo = (
    52.0 + 0.1 * Z
    + 1.8 * np.sin(2.0 * np.pi * X / 48.0 + 0.3)
    + 1.2 * np.sin(2.0 * np.pi * Z / 45.0)
    + 2.5 * (g2(X, Z, 25.0, -5.0, 8.0) + g2(X, Z, -25.0, 0.0, 8.0))
).astype(np.float32)                                    # limite occipitale

z_tent = (
    -30.0
    + 1.5 * np.sin(2.0 * np.pi * X / 40.0)
    + 1.0 * np.sin(2.0 * np.pi * Y / 35.0)
    + 2.0 * (g2(X, Y, 0.0, 55.0, 10.0) + g2(X, Y, 30.0, 40.0, 8.0))
).astype(np.float32)                                    # tente du cervelet

y_if = (
    24.0
    + 1.5 * np.sin(2.0 * np.pi * Z / 30.0 + 0.5)
    + 1.0 * np.sin(2.0 * np.pi * X / 35.0)
).astype(np.float32)                                    # cervelet / tronc

fac_tent = np.clip((Y - 20.0) / 10.0, 0.0, 1.0).astype(np.float32)
c_tent = ((z_tent - Z) * fac_tent - 1000.0 * (1.0 - fac_tent)).astype(np.float32)  # cerveau au-dessus de la tente
fac_bs = np.clip((-37.0 - Z) / 5.0, 0.0, 1.0).astype(np.float32)
c_bs = ((r_bs - d_bs) * fac_bs - 1000.0 * (1.0 - fac_bs)).astype(np.float32)       # cerveau hors du tronc
del fac_tent, fac_bs, r_bs, d_bs

D = np.float32(CLEARANCE)

# ---------- DEFINITION DES 10 PIECES ----------
pieces = []


def add(name, base, constraints):
    pieces.append((name, base, list(constraints)))


for cote, mid in (("Gauche", X - w_mid + D), ("Droite", w_mid - X + D)):
    commun = [c_tent + D, c_bs + D]
    add("01_Frontal_" + cote, brain, [mid, Y - yc + D] + commun)
    add("02_Parietal_" + cote, brain, [mid, yc - Y + D, zl - Z + D, Y - yo + D] + commun)
    add("03_Temporal_" + cote, brain, [mid, Z - zl + D, Y - yo + D] + commun)
    add("04_Occipital_" + cote, brain, [mid, yo - Y + D] + commun)

add("09_Cervelet", cerebellum, [Z - z_tent + D, y_if - Y + D])
add("10_Tronc_cerebral", brainstem, [Y - y_if + D])

# ---------- MARCHING CUBES ----------
manifest = {
    "unite": "mm",
    "jeu_emboitement_mm": round(2 * CLEARANCE * float(SCALE[0]), 2),
    "facteur_echelle": [float(v) for v in SCALE],
    "pieces": [],
}
all_meshes = []

print("Extraction des maillages ...", flush=True)
for name, base, constraints in pieces:
    field = base
    for c in constraints:
        field = np.maximum(field, c)
    print("    champ {0}: min={1:.2f} max={2:.2f}".format(
        name, float(field.min()), float(field.max())), flush=True)
    if float(field.min()) >= 0:
        print("    ATTENTION: piece vide, ignoree", flush=True)
        continue
    verts, faces, _, _ = marching_cubes(
        field, level=0.0, spacing=(DX, DX, DX),
        gradient_direction="descent", allow_degenerate=False, step_size=1,
    )
    verts = verts + np.array([xs[0], ys[0], zs[0]], dtype=np.float32)
    del field
    mesh = trimesh.Trimesh(vertices=verts, faces=faces, process=False)
    if mesh.volume < 0:
        mesh.faces = mesh.faces[:, ::-1]
    mesh.update_faces(mesh.nondegenerate_faces())
    mesh.remove_unreferenced_vertices()
    mesh.vertices = (mesh.vertices * SCALE).astype(np.float32)
    comps = mesh.split(only_watertight=False)
    if len(comps) > 1:
        comps = sorted(comps, key=lambda m: abs(m.volume), reverse=True)
        keep = [m for m in comps if abs(m.volume) > 0.01 * abs(comps[0].volume)]
        mesh = trimesh.util.concatenate(keep) if len(keep) > 1 else keep[0]
    path = os.path.join(OUT, name + ".stl")
    mesh.export(path)
    ext = mesh.extents
    info = {
        "nom": name,
        "fichier": os.path.basename(path),
        "faces": int(len(mesh.faces)),
        "volume_cm3": round(abs(float(mesh.volume)) / 1000.0, 1),
        "dimensions_mm": [round(float(v), 1) for v in ext],
    }
    manifest["pieces"].append(info)
    all_meshes.append(mesh)
    print("  {0:24s} {1:7d} facettes  {2:6.1f} cm3  {3}".format(
        name, len(mesh.faces), info["volume_cm3"],
        " x ".join("{:.0f}".format(v) for v in ext)), flush=True)

# Modele complet (tous les shells dans un seul fichier, pour apercu)
full = trimesh.util.concatenate(all_meshes)
full.export(os.path.join(OUT, "Cerveau_complet.stl"))
manifest["dimensions_totales_mm"] = [round(float(v), 1) for v in full.extents]
manifest["volume_total_cm3"] = round(sum(p["volume_cm3"] for p in manifest["pieces"]), 1)

with open(os.path.join(BASE, "manifeste.json"), "w", encoding="utf-8") as f:
    json.dump(manifest, f, ensure_ascii=False, indent=2)

print("Termine en {:.1f}s - dimensions globales : {} mm".format(
    time.time() - t0, manifest["dimensions_totales_mm"]), flush=True)
