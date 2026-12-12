# CONTEXTE COMPACT — ÉVAL'ARCADE

## Demande
Jeu sérieux 16 bits arcade pour former des enseignants à l'évaluation par compétences.
Classe de 20 élèves, situations, choix et décisions. Choix du personnage homme/femme.
Boutons RETOUR / QUITTER / PARAMÈTRES. Contenu ancré sur les données validées de
l'évaluation par compétences et la taxonomie de Bloom. Utiliser Blender et Godot présents
sur le PC.

## Environnement (vérifié 24 novembre 2026)
- Godot 4.7.2 stable :
  `P:\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe`
- Blender 5.3.0 :
  `P:\Downloads\blender-5.3.0-windows-x64\blender-5.3.0-windows-x64\blender.exe`
- Python 3.13 (`py`) pour la synthèse audio ; GPU Intel intégré, Windows, 16 Go RAM.
- Projet racine :
  `\\DC2K22-PEDAGO\hager$\Documents\Projet par défaut\EvalArcade_Godot`

## Décisions de conception
- Résolution interne 640 × 360, étirement `viewport` pixel-perfect vers 1280 × 720,
  filtre `NEAREST`, renderer `gl_compatibility` (léger, compatible intégré/Web).
- Palette arcade : bleu nuit `#0d0d20`, violet `#6c5ce7`, cyan `#29d6ff`, jaune `#ffd93d`,
  rose `#ff3caa`, vert `#3ddc84`.
- UI construite en code (`PixelUI`), jamais de scènes .tscn d'écran : un seul `main.tscn`
  et des scripts d'écran instanciés au changement d'état.
- Données pédagogiques externes en JSON, aucune donnée figée dans le code.
- Chaque situation = 1 élève concerné + 1 décision + 4 options dont 1 correcte + feedback
  + explication + références. 24 situations (2 à 6 par niveau de Bloom), ordre des questions
  et des réponses mélangé à chaque partie, bonne réponse toujours à une position différente
  de la question précédente.
- Feedback immédiat obligatoire : c'est l'objet d'apprentissage, le score n'est qu'un
  retour de jeu.
- Superpositions bloquantes (paramètres, pause, confirmation) avec compteur
  `Game.overlay_profondeur` pour éviter les collisions d'entrées clavier.

## Structure / interfaces (à respecter)
```
project.godot, icon.svg
assets/sprites/{teacher_m,teacher_f}_{0..4}.png, student_0..7.png           (pixel art Python)
assets/sprites/{teacher_m,teacher_f}_hd_{0..4}.png, student_hd_0..7.png    (définition 5x)
assets/sprites/{teacher_m,teacher_f}_uhd_{0..4}.png, student_uhd_0..7.png (définition 10x)
assets/sprites/{teacher_m,teacher_f}_portrait_{0..4}.png, student_portrait_0..7.png (recadrés)
assets/backgrounds/{title,selection,classroom,grid}.png            (pixel art Python)
assets/ui/{panel,button}_*.png, icons/*.png                        (nine-patch Python)
assets/audio/{music_title,music_game,music_result,sfx_*}.wav       (Python)
assets/fonts/{PressStart2P-Regular,Silkscreen-Regular}.ttf + OFL   (Google Fonts)
assets/shaders/scanlines.gdshader
data/{bloom,competences,evaluation,eleves,situations}.json
scripts/autoload/{game,sfx}.gd
scripts/main.gd
scripts/ui/{pixel_ui,toolbar,settings_overlay,pause_overlay,confirm_overlay}.gd
scripts/screens/{title,selection,game,result,sources}.gd
scenes/main.tscn
tools/pixelart/generate_art.py
tools/blender/generate_sprites.py  (legacy)
tools/generate_audio.py
docs/{README,PEDAGOGIE,SOURCES,CONTEXT,ASSETS,LICENSES}.md
docs/screenshots/{title,select,game,result,sources}.png
```

### Schémas JSON
- `bloom.json` : `{version, titre, source, niveaux:[{id,rang,nom,verbes,description,couleur}],
  dimensions_du_savoir:[{id,nom,description}]}`
- `competences.json` : `{version, titre, source, domaines:[{id,nom,competences:[{id,libelle}]}],
  competences_clefs:[id...]}`
- `evaluation.json` : `{version, sources:[{id,titre,editeur,url}],
  fonctions:[{id,nom,definition,moment,usage,source}],
  echelles:[{id,nom,niveaux:[{rang,nom,couleur}]}], principes:[{id,nom,definition,source}]}`
- `eleves.json` : `{version, classe, eleves:[{id,prenom,profil,besoin,variant,detail}]}`
- `situations.json` : `{version, situations:[{id,titre,bloom,competences:[],evaluation,
  principe,eleve,contexte,question,options:[{texte,correct,feedback}],explication,source}]}`

## Avancement (24 novembre 2026)
- [x] Environnement vérifié (Godot, Blender, Python)
- [x] Référentiels identifiés, sourcés et traduits en JSON (`data/`)
- [x] 20 élèves fictifs + 24 situations pédagogiques avec feedback et correction
- [x] Pixel art 16 bits haute qualité : 72 sprites dont 18 en définition 10×
  (480×640 / 240×320) et 18 portraits recadrés affichés à l'échelle 1,
  5 poses H/F, 4 décors, 17 textures/icônes UI nine-patch
- [x] 10 fichiers audio synthétisés (3 musiques + 7 effets)
- [x] Moteur Godot : 5 écrans, 4 superpositions, toolbar, paramètres persistants, export CSV
- [x] Validation `--editor --quit` : 0 erreur de script
- [x] Captures des 5 écrans : 0 erreur
- [x] Partie automatique `--autoplay` : 24 décisions → bilan, 0 erreur de script

## Tests reproductibles
```powershell
$exe = 'P:\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe'
$proj = '\\DC2K22-PEDAGO\hager$\Documents\Projet par défaut\EvalArcade_Godot'
& $exe --headless --path $proj --editor --quit
& $exe --path $proj -- --autoplay
& $exe --path $proj -- --screen=game "--capture=$proj\docs\screenshots\game.png"
```
