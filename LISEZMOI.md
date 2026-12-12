# Place d'Armes — Douai (59500)

Promenade 3D libre sur la place d'Armes de Douai, reconstituée à partir de données
cartographiques réelles (OpenStreetMap) et d'imagerie aérienne (Esri World Imagery),
modélisée dans **Blender 5.3** et jouable dans **Godot 4.7**.

![Vue de la place](Apercus/02_la_place.png)

---

## 1. Lancer le jeu tout de suite

Double-cliquez sur :

```
Jeu_Godot\export\Place_Armes_Douai.exe
```

ou sur `LANCER_LE_JEU.bat` à la racine du dossier.

L'exécutable est **autonome** (moteur + ressources embarqués, ~117 Mo) : aucune
installation n'est nécessaire.

> Windows peut afficher un avertissement SmartScreen (application non signée) :
> *Informations complémentaires* → *Exécuter quand même*.

## 2. Commandes

| Touche | Action |
|---|---|
| **ZQSD** / **WASD** / **flèches** | Se déplacer |
| **Maj** (maintenu) | Courir |
| **Espace** | Sauter |
| **Souris** | Orienter la caméra (vue troisième personne) |
| **Molette** | Zoomer / dézoomer |
| **Échap** | Libérer le curseur de la souris |
| **Clic** | Reprendre le contrôle de la caméra |
| **R** | Revenir au point de départ |

La disposition AZERTY (ZQSD) et QWERTY (WASD) sont toutes les deux reconnues.

Le personnage démarre à l'est de la place et regarde vers le **beffroi** et l'**hôtel
de ville**. Les noms des principaux points d'intérêt s'affichent en surimpression 3D :
BEFFROI, HÔTEL DE VILLE, FONTAINES, KIOSQUE, SÉLÉNÉ.

## 3. Contenu du dossier

```
Douai_Place_Armes/
├── LISEZMOI.md                  ce document
├── LANCER_LE_JEU.bat            lancement rapide sous Windows
├── Jeu_Godot/                   projet Godot 4.7 complet
│   ├── project.godot
│   ├── Main.tscn                scène principale
│   ├── Player.tscn              personnage (capsule de collision)
│   ├── scripts/
│   │   ├── Game.gd              décor, collisions, lumière, interface
│   │   └── Player.gd            contrôleur troisième personne
│   ├── assets/
│   │   ├── place_darmes.glb     décor exporté de Blender (~9,6 Mo)
│   │   └── personnage.glb       personnage riggé + animations
│   ├── export/
│   │   └── Place_Armes_Douai.exe   jeu Windows autonome
│   ├── icon.png / icon.ico
│   └── export_presets.cfg
├── Blender/                     sources 3D et scripts de génération
│   ├── Place_Armes_Douai.blend  scène complète (décor, caméra, soleil)
│   ├── Personnage.blend         personnage + squelette + animations
│   ├── build_douai.py           génère le décor depuis OSM
│   ├── build_character.py       génère le personnage
│   ├── make_textures.py         génère les textures de façades/toits
│   ├── make_icon.py             génère l'icône
│   ├── render_previews.py       rendus de présentation
│   ├── douai_map_big.osm        données OpenStreetMap utilisées
│   └── assets/                  textures + photo satellite du sol
└── Apercus/                     rendus PNG de présentation
```

## 4. Comment la place a été reconstituée

### Données réelles
- **Emprises des bâtiments** : OpenStreetMap (API 0.6), zone
  `3.0779, 50.3661 → 3.0849, 50.3696`. **654 bâtiments** extrudés.
- **Sol** : photo satellite **Esri World Imagery** (2048 × 1536 px) couvrant
  environ **480 × 360 m**, plaquée à l'échelle 1:1.
- **Mobilier urbain** : arbres (`natural=tree`, 53 sujets), fontaines
  (`amenity=fountain`), kiosque, bancs, lampadaires.
- **Hôtel de ville** (OSM way 61491490) et **beffroi** (nœud 510346847) placés à
  leurs coordonnées réelles.

### Géoréférencement
- Origine locale : `50.36780 N, 3.08140 E`.
- 1 unité = 1 mètre ; dans Godot, **+X = est**, **−Z = nord**, **+Y = haut**.
- La place s'étend d'environ x = +19 à +179 m et z = −40 à +61 m, avec l'hôtel de
  ville et le beffroi à l'ouest.

### Modélisation Blender
- Façades et toitures générées par script (textures procédurales 512² : pierre,
  crème, beige, brique, ocre, ardoise).
- **Beffroi** haut d'environ 62 m : tour de 10,4 m de côté, corniche, toit
  pyramidal en ardoise, lanternon, flèche dorée et **4 horloges** (cadran, aiguilles).
- **Hôtel de ville** : volume en pierre de 17 m, toit plat.
- Fontaines avec bassin, eau et jet ; kiosque à toit conique ; arbres et
  lampadaires basse définition ; texte « PLACE D'ARMES » au sol.
- **Personnage** low-poly (1,78 m) : squelette complet (hanches, colonne, tête,
  bras, jambes), matériaux, **deux animations** (`Marche`, `Repos`) exportées en glTF.

### Godot
- Contrôleur `CharacterBody3D` avec accélération, gravité, saut, course et
  rotation progressive du personnage vers la direction de déplacement.
- Caméra troisième personne orbitale, anticollision par raycast, zoom molette.
- **Collisions maillées** générées au chargement à partir du décor (bâtiments,
  beffroi, sol, fontaines, kiosque, bancs).
- Éclairage : ciel procédural, soleil directionnel avec ombres, brume légère.
- Interface : titre, aide des commandes, crédits et étiquettes 3D des monuments.
- Limites invisibles aux bords de la carte pour éviter de tomber dans le vide.

## 5. Ouvrir et modifier

### Godot 4.7
1. Ouvrir Godot 4.7.
2. **Importer** le projet `Jeu_Godot/project.godot`.
3. Attendre la fin de l'importation des `.glb` (quelques secondes).
4. **F5** pour jouer.

Pour réexporter l'exécutable : *Projet → Exporter → Windows Desktop* (les
modèles d'export 4.7.2 doivent être installés).

### Blender 5.3
- Ouvrir `Blender/Place_Armes_Douai.blend` ou `Blender/Personnage.blend`.
- Régénérer le décor :

```
blender -b --python Blender/build_douai.py
```

- Régénérer le personnage :

```
blender -b --python Blender/build_character.py
```

Les scripts utilisent `Blender/assets/` et `Blender/douai_map_big.osm`. Le décor
est exporté en `place_darmes.glb`, à recopier dans `Jeu_Godot/assets/`.

## 6. Notes et limites

- Reconstitution **approximative et non officielle** : les hauteurs des bâtiments
  ne sont pas toutes renseignées dans OpenStreetMap et ont été estimées (7 à 16 m),
  les toits sont simplifiés (faîtage ou toit plat).
- Le sol est une **photo aérienne**, pas un pavage modélisé.
- Les arbres, lampadaires et textes au sol ne sont pas solides (on peut les
  traverser) ; les bâtiments, fontaines, bancs et le kiosque le sont.
- Pas de son ni de PNJ.
- Code postal de Douai : **59500**.
- Performance visée : 60 images/s sur un PC récent en rendu *GL Compatibility*.

## 7. Crédits et licences

- Données cartographiques : **© les contributeurs OpenStreetMap**, licence
  **ODbL** — <https://www.openstreetmap.org/copyright>.
- Imagerie aérienne : **Esri World Imagery** (Esri, Maxar, Earthstar Geographics
  et la communauté SIG).
- Textures de façades et de toits : générées pour ce projet.
- Réalisé avec **Blender 5.3** et **Godot 4.7.2**.
- Projet créé à des fins de démonstration / promenade virtuelle.

Bon séjour sur la place d'Armes !
