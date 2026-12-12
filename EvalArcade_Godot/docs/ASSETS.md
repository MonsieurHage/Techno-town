# ASSETS — ÉVAL'ARCADE (pixel art haute qualité 16 bits)

Tous les visuels sont **dessinés pixel par pixel** par `tools/pixelart/generate_art.py`
(Python + Pillow, aucun asset tiers). L'audio est synthétisé par `tools/generate_audio.py`.
Seules deux polices libres sont embarquées (voir `LICENSES.md`).

> Le style reste résolument 16 bits : palette limitée, contours d'un pixel, ombres
> portées, biseaux et trames discrètes. La différence avec la première version tient
> au niveau de finition : personnages 48×64 / 24×32 au lieu de 32×48 / 16×24,
> quatre poses animées, décors complets et interface en textures nine-patch.

---

## 1. Personnages (72 PNG, dont 36 en haute définition)

Scripts : `tools/pixelart/generate_art.py` puis `tools/pixelart/generate_uhd.py`
→ dossier `assets/sprites/`.

| Fichier | Taille | Contenu |
|---|---|---|
| `teacher_m_0..4.png` | 48 × 64 | Professeur : 5 poses (neutre, geste, explication, livre, pointeur) |
| `teacher_f_0..4.png` | 48 × 64 | Professeure : 5 poses, cheveux longs, collier, jupe |
| `student_0..7.png` | 24 × 32 | 8 élèves pour la grille de la classe |
| `teacher_m_hd_0..4.png` | 240 × 320 | Professeur HD 5×, 5 poses |
| `teacher_f_hd_0..4.png` | 240 × 320 | Professeure HD 5×, 5 poses |
| `student_hd_0..7.png` | 120 × 160 | 8 élèves HD 5× |
| `teacher_m_uhd_0..4.png` | 480 × 640 | **Professeur ultra HD 10×**, 5 poses |
| `teacher_f_uhd_0..4.png` | 480 × 640 | **Professeure ultra HD 10×**, 5 poses |
| `student_uhd_0..7.png` | 240 × 320 | **8 élèves ultra HD 10×** |
| `teacher_m_portrait_0..4.png` | 300 × 320 | Portraits recadrés (tête + torse) pour l'accueil et la sélection |
| `teacher_f_portrait_0..4.png` | 300 × 320 | Portraits recadrés (tête + torse) |
| `student_portrait_0..7.png` | 120 × 160 | Portraits recadrés pour le feedback |

Les sprites HD sont dessinés sur une grille 5× plus fine, avec iris, cils, mèches,
plis, coutures, montre, pages du livre et pointeur. La passe **ultra HD** agrandit
ces dessins par un facteur entier de 2 (grille 10×) puis ajoute de vrais détails
d'un pixel : micro-ombrage des aplats, reflets supplémentaires dans les yeux,
mèches plus fines, trame de tissu, coutures et semelles. Rien n'est étiré : tous
les portraits sont affichés à l'échelle 1.

Mesure : un professeur passe de 33 couleurs (48×64) à 113 (240×320), puis à
**160 couleurs en 480×640** ; un élève de 17 à 52 puis à **99**. Les portraits
recadrés (300×320 pour les professeurs, 120×160 pour les élèves) montrent ces
détails à l'échelle 1 sur l'accueil, la sélection et le feedback. Les petits
sprites restent utilisés pour la grille des 20 élèves.

Régénération :

```powershell
py "$proj\tools\pixelart\generate_art.py" --out "$proj\assets"
```

L'ancien générateur Blender (`tools/blender/generate_sprites.py`) est conservé à titre
de référence historique, mais la pipeline active est le générateur Python ci-dessus.

---

## 2. Décors (4 PNG)

`assets/backgrounds/` :

| Fichier | Taille | Usage |
|---|---|---|
| `title.png` | 640 × 360 | Accueil : ciel étoilé, guirlande, bibliothèque, tableau, plante |
| `selection.png` | 640 × 360 | Sélection : tableau d'écolier, fenêtre ensoleillée, plancher, plante |
| `classroom.png` | 248 × 216 | Salle de classe dans le panneau des 20 élèves |
| `grid.png` | 640 × 360 | Fond sobre du bilan, des sources et des superpositions |

Les décors utilisent des dégradés paliers (16 crans), une trame de fond quasi invisible,
des tableaux noirs avec traces de craie, des fenêtres avec ciel et nuages, des étagères
de livres colorés et des guirlandes. Le tout reste suffisamment discret pour que
le texte reste lisible.

---

## 3. Interface texturée (17 PNG)

`assets/ui/` contient des **textures nine-patch** 24×24 (boutons) et 32×32 (panneaux),
déclinées en 5 couleurs d'accent : `violet`, `cyan`, `vert`, `rose`, `jaune`, plus
`button_pressed.png`. Chaque texture comporte :

- un contour d'un pixel,
- un liseré coloré renforcé aux quatre coins,
- un biseau clair en haut à gauche et sombre en bas à droite,
- des encoches décoratives pour les panneaux.

`PixelUI.style()` sélectionne la texture selon la couleur de bord demandée et
`StyleBoxTexture` étire uniquement la zone centrale : les cadres gardent donc toujours
la même épaisseur, quelle que soit la taille du widget. Le rendu est remplacé
automatiquement dans tous les écrans et toutes les superpositions.

`assets/ui/icons/` : 6 icônes 12×12 — `star`, `clock`, `book`, `check`, `cross`, `gear` —
placées à côté des titres, du score, du chronomètre et des en-têtes de colonnes.

---

## 4. Audio (10 WAV)

`tools/generate_audio.py` — bibliothèque standard Python uniquement (`wave`, `math`,
`struct`). Ondes carrées / triangles, enveloppes attaque-relâchement, 22 050 Hz mono 16 bits.

| Fichier | Rôle |
|---|---|
| `music_title.wav`, `music_game.wav`, `music_result.wav` | Boucles musicales |
| `sfx_select.wav`, `sfx_confirm.wav`, `sfx_page.wav` | Navigation |
| `sfx_correct.wav`, `sfx_wrong.wav` | Verdicts |
| `sfx_tick.wav`, `sfx_start.wav` | Chronomètre et départ |

Régénération : `py "$proj\tools\generate_audio.py" --out "$proj\assets\audio"`

---

## 5. Polices et shader

- `PressStart2P-Regular.ttf` : titres et étiquettes courtes (OFL 1.1).
- `Silkscreen-Regular.ttf` : textes longs et feedback (OFL 1.1).
- `assets/shaders/scanlines.gdshader` : bandes sombres sur 360 lignes, opacité 0,16,
  appliquées en dernier enfant et désactivables dans les paramètres.

---

## 6. Rendu pixel-perfect

Pour que chaque pixel reste parfaitement net du viewport à l'écran :

- `project.godot` : `window/stretch/scale_mode=1` (zoom **entier** uniquement),
  fenêtre 1280 × 720 = exactement 2 × 640 × 360, aspect `keep`.
- Filtre `NEAREST` (`default_texture_filter=0`) et snapping 2D activé.
- Polices importées avec `antialiasing=0`, `hinting=0`, `subpixel_positioning=0`,
  confirmés aussi à l'exécution dans `game.gd`.
- Textures importées avec `process/fix_alpha_border=false` : les couleurs des pixels
  ne sont pas modifiées sur les bords.
- Toutes les échelles de sprites et d'icônes sont des **entiers** (1 ou 2), et toutes
  les positions le sont aussi. Le décor de la salle mesure exactement 244 × 212,
  soit la taille de son cadre, pour un mapping 1:1 sans étirement.
- Les barres de temps et de progression sont arrondies au pixel près.

Conséquence mesurée sur les captures : le nombre de couleurs différentes chute
(par exemple 399 → 82 pour le bilan), signe qu'il n'y a plus de teintes
intermédiaires dues au lissage.

---

## 7. Captures

`docs/screenshots/{title,select,game,result,sources}.png` : captures réelles du jeu
en 640 × 360, générées avec `--screen=<nom> --capture=<chemin>`. Voir `README.md`.
