# ÉVAL'ARCADE — Former à l'évaluation par compétences

Jeu sérieux **16 bits arcade**, en français, pour former des enseignants (enseignants en
formation initiale ou continue) à l'**évaluation par compétences**. Le joueur incarne un
professeur (homme ou femme) face à une classe de **20 élèves** : à chaque situation, il doit
prendre une décision professionnelle, recevoir un feedback formatif immédiat et voir ses
compétences progresser.

Le jeu est jouable avec Godot 4.7.2 sur le PC présent. Tous les visuels sont du **pixel art
original dessiné en Python (Pillow)** — personnages animés, décors, textures d'interface et
icônes — et toute la musique est synthétisée en Python : aucun asset tiers n'est redistribué
(hormis deux polices sous licence OFL, voir `docs/LICENSES.md`).

---

## 1. Lancer le jeu

**Binaire Godot vérifié sur cette machine :**
`P:\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe`

1. Ouvrir Godot → **Importer** → sélectionner le dossier `EvalArcade_Godot` (`project.godot`).
2. Appuyer sur **F5** (scène principale : `scenes/main.tscn`).
3. Choisir son avatar (M. / Mme), puis **COMMENCER LA MISSION**.

Résolution interne **640 × 360**, agrandie en pixel-perfect (fenêtre 1280 × 720), filtre
`NEAREST`, palette arcade, musique chiptune, scanlines activables.

### Ligne de commande (utile pour les tests)

```powershell
$exe  = 'P:\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe'
$proj = '\\DC2K22-PEDAGO\hager$\Documents\Projet par défaut\EvalArcade_Godot'

# Validation des scripts sans lancer le jeu
& $exe --headless --path $proj --editor --quit

# Partie automatique complète (24 décisions puis bilan)
& $exe --path $proj -- --autoplay

# Capture d'un écran précis (fenêtré)
& $exe --path $proj -- --screen=game "--capture=$proj\docs\screenshots\game.png"
# Valeurs de --screen : title | select | game | feedback | result | sources
```

Le bilan de la partie automatique est écrit dans `user://autoplay_report.txt`.

---

## 2. Commandes et interface

| Action | Touches / souris |
|---|---|
| Naviguer dans les menus et les 4 réponses | ↑ / ↓ (ou ← / → selon l'écran) |
| Valider | **Entrée** ou clic |
| Réponse rapide | **1 / 2 / 3 / 4** |
| Ouvrir le menu pause | **Échap** |
| Modifier un réglage | ← / → dans **PARAMÈTRES** |
| Boutons permanents | **RETOUR** · **PARAMÈTRES** · **QUITTER** (en haut à droite) |

Le menu pause propose : Reprendre, Paramètres, Retour au menu, Quitter.
Les paramètres (musique, effets, scanlines, chronomètre, difficulté Facile/Normal/Expert)
sont sauvegardés dans `user://parametres.cfg`.

---

## 3. Boucle de jeu

1. **Titre** → JOUER / PARAMÈTRES / SOURCES VALIDÉES / QUITTER.
2. **Sélection du personnage** : professeur ou professeure, avec aperçu de la classe.
3. **Mission** : 24 situations, chacune centrée sur un élève de la classe. L'ordre des
   questions et des 4 réponses est mélangé à chaque partie ; la bonne réponse ne reste
   jamais à la même position d'une question à la suivante.
   - un contexte de classe, une décision à prendre, 4 réponses possibles ;
   - un chronomètre (30 s / 20 s / 12 s selon la difficulté) ;
   - après la réponse : verdict, points, explication courte et, en cas d'erreur,
     la bonne réponse avec pourquoi le choix retenu n'aide pas ; références Bloom /
     compétence / fonction de l'évaluation / source.
4. **Bilan** : score, taux de réussite, couverture des 6 niveaux de Bloom, compétences
   professionnelles mobilisées, rang, export CSV des réponses.

Les 20 élèves sont nommés et typés (en difficulté, avancé, allophone, timide…) : la
situation met toujours en avant l'élève concerné dans la classe.

---

## 4. Contenu pédagogique

Les données sont **séparées du code** dans `data/` :

| Fichier | Contenu |
|---|---|
| `data/bloom.json` | Taxonomie révisée (Anderson & Krathwohl, 2001), 6 niveaux + dimensions du savoir |
| `data/competences.json` | 14 compétences communes + 5 compétences propres aux professeurs (référentiel officiel) |
| `data/evaluation.json` | 3 fonctions de l'évaluation, 2 échelles de maîtrise à 4 niveaux, 5 principes |
| `data/eleves.json` | Les 20 élèves de la classe |
| `data/situations.json` | 24 situations × 4 options, avec feedback, explication et source |

Détail complet, tableau des situations et précisions d'honnêteté scientifique :
[`docs/PEDAGOGIE.md`](docs/PEDAGOGIE.md). Références : [`docs/SOURCES.md`](docs/SOURCES.md).

> ⚠️ Ce jeu est un **support de formation**. Les référentiels utilisés sont publics et
> reconnus, mais le jeu ne constitue pas une certification officielle.

---

## 5. Architecture technique

- **Godot 4.7.2 / GDScript**, renderer `gl_compatibility`, 640 × 360 pixel-perfect.
- **Autoloads** : `Game` (données JSON, état de partie, paramètres, export CSV) et `Sfx`
  (musiques et effets synthétisés).
- **UI 100 % construite en code** via `scripts/ui/pixel_ui.gd` : panneaux, boutons, barres,
  texte pixel, scanlines (shader `assets/shaders/scanlines.gdshader`).
- **Écrans** : `scripts/screens/{title,selection,game,result,sources}.gd`.
- **Superpositions** : `Toolbar`, `SettingsOverlay`, `PauseOverlay`, `ConfirmOverlay`.
- **Assets** : `assets/sprites/*.png` (72 sprites : 18 standard, 18 HD 5×,
  18 ultra HD 10× et 18 portraits recadrés, 5 poses animées pour chaque professeur),
  `assets/backgrounds/*.png` (décors), `assets/ui/**/*.png` (panneaux et boutons nine-patch,
  icônes), `assets/audio/*.wav` (Python), `assets/fonts/*.ttf` (OFL). Le tout est généré par
  `tools/pixelart/generate_art.py`.

Génération / régénération :

```powershell
# 72 sprites (dont 18 ultra HD 10×), 4 décors, 17 textures/icônes UI
py "$proj\tools\pixelart\generate_art.py" --out "$proj\assets"

# 10 fichiers audio (3 musiques + 7 effets)
py "$proj\tools\generate_audio.py" --out "$proj\assets\audio"
```

Détails : [`docs/ASSETS.md`](docs/ASSETS.md).

---

## 6. Captures

Les écrans suivants sont fournis dans `docs/screenshots/` : `title.png`, `select.png`,
`game.png`, `result.png`, `sources.png` (640 × 360, rendu réel du jeu).

---

## 7. État

Projet complet et testé : validation des scripts sans erreur, captures des 5 écrans sans
erreur, partie automatique complète (24 situations → bilan) sans erreur de script.
Dernière validation : 24 novembre 2026 — Godot 4.7.2, Blender 5.3.0, Python 3.13.
