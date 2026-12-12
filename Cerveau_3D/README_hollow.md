# Cerveau didactique — version CREUSE (remplissage partiel)

Nouveau document Fusion : **`Cerveau_didactique_Creux`** (enregistré dans le projet cloud).

## Principe

Même découpe et mêmes dimensions que la version pleine (140 × 167 × 157 mm),
mais chaque pièce est une **coquille de 2 mm d'épaisseur** environ, avec un
**orifice de remplissage de 14 mm** placé au sommet de la région.

L'intérieur n'est donc pas modélisé : vous pouvez remplir partiellement chaque
coquille (résine, plâtre, mousse, sable, etc.) selon l'exercice.

## Les 10 pièces

| Fichier | Région | Couleur dans Fusion |
|---|---|---|
| `01_Frontal_Gauche.stl` | Frontal gauche | Bleu clair |
| `01_Frontal_Droite.stl` | Frontal droit | Bleu foncé |
| `02_Parietal_Gauche.stl` | Pariétal gauche | Vert clair |
| `02_Parietal_Droite.stl` | Pariétal droit | Vert foncé |
| `03_Temporal_Gauche.stl` | Temporal gauche | Orange clair |
| `03_Temporal_Droite.stl` | Temporal droit | Orange foncé |
| `04_Occipital_Gauche.stl` | Occipital gauche | Violet clair |
| `04_Occipital_Droite.stl` | Occipital droit | Violet foncé |
| `09_Cervelet.stl` | Cervelet | Rouge |
| `10_Tronc_cerebral.stl` | Tronc cérébral | Gris |

Dans Fusion, les corps portent le suffixe `_Creux`.

## Fichiers

- `STL_hollow/` : les 10 coquilles + `Cerveau_complet_creux.stl` (aperçu)
- `manifeste_hollow.json` : épaisseur, diamètre d'orifice, volumes de paroi, positions des orifices
- `generate_brain_hollow.py` : générateur Python de cette version
- `fusion_scripts/build_hollow_fusion.py` : script d'import dans Fusion

## Remarques

- Toutes les coquilles sont étanches (*watertight*).
- De très petites perforations subsistent localement au niveau des circonvolutions
  les plus fines ; elles servent d'évents à l'air pendant le remplissage.
- Impression : couche 0,15–0,20 mm, remplissage 5–10 %, supports utiles sous
  l'orifice et les tenons. Orientation conseillée : orifice vers le haut.
