# Cerveau humain didactique — 10 pièces emboîtables

Modèle 3D créé dans **Autodesk Fusion** (document cloud `Cerveau_didactique`)
et exporté en STL pour l'impression 3D.

## Taille réelle

- Dimensions globales : **140 × 167 × 157 mm** (largeur × longueur × hauteur, tronc compris)
- Cerveau seul : environ **140 × 167 × 110 mm**
- Volume total : **≈ 1 447 cm³** (ordre de grandeur d'un cerveau adulte)

## Les 10 pièces

| Fichier | Région | Couleur dans Fusion |
|---|---|---|
| `01_Frontal_Gauche.stl` | Lobe frontal gauche | Bleu clair |
| `01_Frontal_Droite.stl` | Lobe frontal droit | Bleu foncé |
| `02_Parietal_Gauche.stl` | Lobe pariétal gauche | Vert clair |
| `02_Parietal_Droite.stl` | Lobe pariétal droit | Vert foncé |
| `03_Temporal_Gauche.stl` | Lobe temporal gauche | Orange clair |
| `03_Temporal_Droite.stl` | Lobe temporal droit | Orange foncé |
| `04_Occipital_Gauche.stl` | Lobe occipital gauche | Violet clair |
| `04_Occipital_Droite.stl` | Lobe occipital droit | Violet foncé |
| `09_Cervelet.stl` | Cervelet | Rouge |
| `10_Tronc_cerebral.stl` | Tronc cérébral | Gris |

`Cerveau_complet.stl` contient toutes les pièces réunies (aperçu uniquement, une seule coquette multi-solides).

## Emboîtement

Les interfaces ne sont pas des plans droits : elles sont **ondulées** et comportent
des **tenons** (bosses gaussiennes) qui rendent l'assemblage mécanique et évitent
que les pièces glissent. Un jeu de **0,23 mm** est intégré entre les pièces pour
permettre l'impression (légère retouche au papier de verre si besoin).

## Impression conseillée

- FDM : couche 0,15–0,20 mm, remplissage 10–15 %, supports activés (tenons en contre-dépouille)
- Résine : couche 50 µm, orientation inclinée pour limiter les marques de support
- Imprimer chaque pièce séparément, puis assembler en commençant par le tronc cérébral,
  le cervelet, puis les lobes de chaque hémisphère.

## Remarque pédagogique

Il s'agit d'un **modèle anatomique stylisé** : les circonvolutions sont générées
de façon procédurale et non issues d'une IRM. Il est adapté à la présentation des
grandes régions et de leur topologie, mais ne doit pas être utilisé comme
référence anatomique fine (sillons individuels, variabilité interindividuelle).

## Fichiers du projet

- `generate_brain.py` : générateur Python des STL (numpy, scipy/scikit-image, trimesh)
- `manifeste.json` : volumes, dimensions et nombre de facettes de chaque pièce
- `send_to_fusion.ps1` : utilitaire pour envoyer du code Python au panneau Text Commands de Fusion
- `fusion_scripts/` : scripts utilisés dans Fusion (import, couleurs, sauvegarde)
