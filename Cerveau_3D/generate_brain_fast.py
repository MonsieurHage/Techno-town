# -*- coding: utf-8 -*-
"""
Version RAPIDE du cerveau didactique creux :
- memes decoupes et meme taille (140 x 167 x 157 mm)
- circonvolutions ARRONDIES (relief lisse, basse frequence)
- paroi fine (0,8 mm) et large orifice de remplissage (20 mm)
- maillages fortement simplifiees (~2 000 facettes par piece) pour une
  impression totale de l'ordre de 2 heures (0,4 mm buse, 1 perimeter, 0 % remplissage)

Sortie : dossier STL_fast/ et manifeste_fast.json
"""
import json
import os
import time

import numpy as np
from scipy.ndimage import gaussian_filter
from skimage.measure import marching_cubes
import trimesh

BASE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(BASE, "STL_fast")
os.makedirs(OUT, exist_ok=True)

DX = 1.0                      # pas de maillage (mm)
CLEARANCE = 0.12              # jeu de 0,24 mm entre les pieces (impression)
WALL = 1.0                    # epaisseur de paroi (mm) -> 2 perimetres
HOLE_R = 10.0                 # rayon de l'orifice de remplissage (mm)
# Mise a l'echelle reelle (adulte) : 146x185x164 mm -> ~140x167x157 mm
# Le lissage reduit legerement l'encombrement : compensation pour rester a 140x167x157
SCALE = np.array([0.991, 0.920, 0.973], dtype=np.float32)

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
# Reliefs ARRONDIS : basses frequences, amplitudes reduites (plus de sillons fins)
gyri = (
    0.9 * np.sin(0.34 * X + 0.15 * Y) * np.sin(0.31 * Y - 0.20 * Z)
    + 0.6 * np.sin(0.48 * Y + 0.26 * Z) * np.cos(0.40 * X + 0.11 * Z)
    + 0.4 * np.cos(0.55 * Z - 0.22 * X) * np.sin(0.50 * Y + 0.14 * X)
).astype(np.float32)
brain = ((brain_norm - 1.0) * 55.0 - gyri).astype(np.float32)
del brain_norm, gyri

# ---------- CERVELET ----------
cb_norm = ell(0.0, 55.0, -45.0, 48.0, 32.0, 26.0)
folia = (
    0.7 * np.sin(2.0 * np.pi * Z / 11.0 + 0.25 * np.sin(X / 20.0))
    + 0.4 * np.sin(2.0 * np.pi * X / 16.0)
    + 0.25 * np.sin(2.0 * np.pi * Y / 22.0)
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

# ---------- MARCHING CUBES : COQUILLES CREUSES ----------
manifest = {
    "unite": "mm",
    "jeu_emboitement_mm": round(2 * CLEARANCE * float(SCALE[0]), 2),
    "epaisseur_paroi_mm": WALL * float(SCALE[2]),
    "diametre_orifice_mm": round(2 * HOLE_R * float(SCALE[0]), 1),
    "facteur_echelle": [float(v) for v in SCALE],
    "pieces": [],
}
all_meshes = []
origin = np.array([xs[0], ys[0], zs[0]], dtype=np.float32)


def extract(field):
    verts, faces, _, _ = marching_cubes(
        field, level=0.0, spacing=(DX, DX, DX),
        gradient_direction="descent", allow_degenerate=False, step_size=2,
    )
    return trimesh.Trimesh(vertices=verts + origin, faces=faces, process=False)


def clean(mesh):
    if mesh.volume < 0:
        mesh.faces = mesh.faces[:, ::-1]
    mesh.update_faces(mesh.nondegenerate_faces())
    mesh.remove_unreferenced_vertices()
    return mesh


print("Extraction des coquilles ...", flush=True)
for name, base, constraints in pieces:
    solid_field = base
    for c in constraints:
        solid_field = np.maximum(solid_field, c)
    if float(solid_field.min()) >= 0:
        print("    ATTENTION: piece vide, ignoree", flush=True)
        continue

    # Lissage global : circonvolutions arrondies, sans sillons fins
    solid_field = gaussian_filter(solid_field, sigma=1.5)

    # Orifice de remplissage place sur le point le plus haut de la piece
    solid = clean(extract(solid_field))
    zmax = float(solid.vertices[:, 2].max())
    top = solid.vertices[solid.vertices[:, 2] > zmax - 1.0]
    cx, cy, cz = [float(v) for v in top.mean(axis=0)]
    cz += 0.6

    # Coquille : surface externe detaillee, surface interne lisee (evite que
    # les circonvolutions fines percent la paroi et creent des micro-trous).
    inner_field = gaussian_filter(solid_field, sigma=1.0)
    shell_field = np.maximum(solid_field, -inner_field - WALL)
    del solid
    # Champ negatif hors de la sphere, positif dedans : retire la matiere de l'orifice
    hole = HOLE_R - np.sqrt((X - cx) ** 2 + (Y - cy) ** 2 + (Z - cz) ** 2)
    field = np.maximum(shell_field, hole)
    del solid_field, shell_field, hole

    mesh = clean(extract(field))
    mesh.vertices = (mesh.vertices * SCALE).astype(np.float32)

    # Les petites bulles internes (Euler negatif) sont des residus de champ :
    # on garde la plus grande coquille, puis on rebouche les micro-trous.
    comps = mesh.split(only_watertight=False)
    comps = sorted(comps, key=lambda m: abs(m.volume), reverse=True)
    mesh = comps[0]
    for comp in comps[1:]:
        if abs(float(comp.volume)) > 0.005 * abs(float(mesh.volume)):
            mesh = trimesh.util.concatenate([mesh, comp])
    try:
        mesh.fill_holes()  # modifie le maillage en place, renvoie un bool
    except Exception:
        pass
    mesh = clean(mesh)

    # Le pas de marching_cubes (step_size=2) assure directement un maillage
    # leger ET etanche ; la simplification classique cassait l'etancheite.
    path = os.path.join(OUT, name + ".stl")
    mesh.export(path)
    info = {
        "nom": name,
        "fichier": os.path.basename(path),
        "faces": int(len(mesh.faces)),
        "volume_paroi_cm3": round(abs(float(mesh.volume)) / 1000.0, 1),
        "dimensions_mm": [round(float(v), 1) for v in mesh.extents],
        "orifice_centre_mm": [round(cx * float(SCALE[0]), 1),
                              round(cy * float(SCALE[1]), 1),
                              round(cz * float(SCALE[2]), 1)],
        "euler": int(mesh.euler_number),
        "etanche": bool(mesh.is_watertight),
    }
    manifest["pieces"].append(info)
    all_meshes.append(mesh)
    print("  {0:24s} {1:7d} facettes  {2:6.1f} cm3  euler={3}  {4}".format(
        name, len(mesh.faces), info["volume_paroi_cm3"], info["euler"],
        " x ".join("{:.0f}".format(v) for v in mesh.extents)), flush=True)

# Modele complet (toutes les coquilles dans un seul fichier, pour apercu)
full = trimesh.util.concatenate(all_meshes)
full.export(os.path.join(OUT, "Cerveau_complet_rapide.stl"))
manifest["dimensions_totales_mm"] = [round(float(v), 1) for v in full.extents]

with open(os.path.join(BASE, "manifeste_fast.json"), "w", encoding="utf-8") as f:
    json.dump(manifest, f, ensure_ascii=False, indent=2)

print("Termine en {:.1f}s - dimensions globales : {} mm".format(
    time.time() - t0, manifest["dimensions_totales_mm"]), flush=True)
