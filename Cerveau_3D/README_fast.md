# Cerveau didactique — version RAPIDE « 2 h » (circonvolutions arrondies)

Nouveau document Fusion : **`Cerveau_didactique_2h`** (projet cloud, 10 corps suffixés `_2h`).

## Ce qui a été réduit

| Élément | Version creuse précédente | Version 2 h |
|---|---|---|
| Facettes STL | ≈ 1 070 000 | **136 250** |
| Matière à imprimer | ≈ 300 cm³ | **43 cm³** |
| Paroi | 2 mm | **~1 mm** (1 à 2 périmètres) |
| Orifice de remplissage | 14 mm | **~20 mm** |
| Circonvolutions | fines, anguleuses | **arrondies, basse fréquence** |

Dimensions conservées : **140 × 167 × 157 mm**.

## Réglages d'impression pour ~2 h

Buse **0,6 mm**, couche **0,3 mm**, 1 à 2 périmètres, **0 % de remplissage**,
vitesse 50–60 mm/s. Les 10 pièces tiennent dans un volume de matière d'environ
43 cm³, soit un peu plus d'une heure de dépôt ; avec les déplacements, le
chauffage et les éventuels supports, comptez environ 2 h.

Avec une buse 0,4 mm / couche 0,2 mm, prévoyez plutôt 2 h 30 à 3 h.

## Fichiers

- `STL_fast/` : 10 coquilles + `Cerveau_complet_rapide.stl`
- `manifeste_fast.json` : facettes, volumes, orifices, étanchéité
- `generate_brain_fast.py` : générateur (lissage des circonvolutions + pas de maillage élargi)
- `fusion_scripts/build_fast_fusion.py` : script d'import Fusion

Toutes les pièces sont **étanches** (*watertight*) et prêtes à trancher.
