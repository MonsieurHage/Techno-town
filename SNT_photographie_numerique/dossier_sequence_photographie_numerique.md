# La photographie numérique — SNT, classe de seconde

Dossier de séquence pédagogique prêt à être utilisé dans NotebookLM.

## 1. Référence officielle

- **Programme en vigueur** : programme de sciences numériques et technologie de la classe de seconde générale et technologique, **BO spécial n°1 du 22 janvier 2019** (arrêté du 17-1-2019).
- **Thème 7** : « La photographie numérique ».
- **Durée indicative** : environ 4 semaines (le programme précise que chaque thème a vocation à être enseigné sur une durée d'environ quatre semaines ; l'ordre des thèmes est libre).
- **À noter** : une révision du programme de SNT, intégrant une heure hebdomadaire d'IA et portant l'horaire de SNT à 2 h, est engagée pour la **rentrée 2027** (lettre de saisine du 20 juillet 2026). Le projet de programme devait être publié au plus tard en décembre 2026. La séquence ci-dessous s'appuie donc sur le **texte réglementaire encore en vigueur (BO 2019)**, tout en signalant les ouvertures vers l'IA.

### Extrait du programme (contenus et capacités attendues)

| Contenus | Capacités attendues |
|---|---|
| Photosites, pixels, résolution (du capteur, de l'image), profondeur de couleur | Distinguer les photosites du capteur et les pixels de l'image en comparant les résolutions du capteur et de l'image selon les réglages de l'appareil. |
| Métadonnées EXIF | Retrouver les métadonnées d'une photographie. |
| Traitement d'image | Traiter par programme une image pour la transformer en agissant sur les trois composantes de ses pixels. |
| Rôle des algorithmes dans les appareils photo numériques | Expliciter des algorithmes associés à la prise de vue. Identifier les étapes de la construction de l'image finale. |

### Exemples d'activités proposés par le BO

- Programmer un algorithme de passage d'une image couleur à une image en niveaux de gris : par moyenne des pixels RVB ou par changement de modèle de représentation (RVB → TSL, saturation mise à zéro, retour au RVB).
- Programmer un algorithme de passage au négatif d'une image.
- Programmer un algorithme d'extraction de contours par comparaison entre pixels voisins et utilisation d'un seuil.
- Utiliser un logiciel de retouche afin de modifier les courbes de luminosité, de contraste, de couleur d'une photographie.

### Éléments de culture scientifique et technologique (BO)

- **Repères historiques** : 1826 naissance de la photographie argentique ; 1900 photographie en couleurs ; après-guerre généralisation du 24 × 36 et de la visée reflex ; 1969 premiers capteurs CCD ; 1975 premiers appareils numériques ; 2007 arrivée du smartphone.
- **Capteur** : matrice de photosites (4 photosites : 2 verts, 1 bleu, 1 rouge, à l'image des cônes de la rétine) ; résolution du capteur en millions de photosites.
- **Image** : pixels colorés homogènes représentés par trois nombres RVB ; résolution de l'image en mégapixels, pas forcément égale à celle du capteur ; profondeur de couleur généralement de 8 bits par pixel et par couleur.
- **Métadonnées EXIF** : modèle d'appareil, objectif, vitesse, diaphragme, distance de mise au point, auteur, copyright, localisation…
- **Systèmes de couleur** : RVB, TSL (teinte, saturation, lumière).
- **Formats** : RAW, BMP, TIFF, JPEG ; compressés ou non, avec ou sans perte.
- **Algorithmes** : exposition, mise au point, stabilisation, focus-peaking, rafales ; développement (contraste, balance des blancs, netteté, correction des distorsions) ; compression ; fusion d'images (HDR, panoramas, super-résolution, focus stacking, réduction du bruit).
- **Impacts** : photographie archive / à partager / utilitaire ; droit à l'oubli ; trucage difficile à détecter ; pistage ; obsolescence des supports ; archivage.

## 2. Problématique de séquence

**« Comment une scène réelle devient-elle un fichier numérique, et que nous disent (ou cachent) les images que nous produisons et partageons ? »**

## 3. Objectifs d'apprentissage

À l'issue de la séquence, l'élève est capable de :

1. Distinguer **photosite** (capteur) et **pixel** (image), et expliquer la différence entre résolution du capteur et résolution de l'image.
2. Décoder la **couleur d'un pixel** (RVB, 8 bits par composante) et calculer le **poids théorique** d'une image non compressée.
3. Retrouver et interpréter les **métadonnées EXIF** d'une photo, notamment la géolocalisation, et en comprendre les enjeux de confidentialité.
4. Comparer les **formats et compressions** (RAW, TIFF, PNG, JPEG) et expliquer la notion de compression avec/sans perte.
5. **Transformer une image par programme** (niveaux de gris, négatif, contours) en agissant sur les composantes RVB.
6. Expliciter le **rôle des algorithmes** dans la prise de vue et la construction de l'image finale (HDR, stabilisation, fusion, IA).
7. Adopter un regard critique sur la **retouche, la manipulation et les images générées** (deepfakes, fake news).

## 4. Proposition de déroulé (6 séances de 1 h, adaptable en 4 × 1 h 30)

### Séance 1 — De l'argentique au smartphone : d'où vient l'image ?
- Accroche : deux photos d'une même scène (argentique / smartphone), comparaison.
- Frise historique interactive (1826, 1900, 1969, 1975, 2007).
- Modélisation : l'appareil photo comme chaîne « lumière → capteur → calcul → fichier ».
- Activité : observer un capteur (photo macro), compter les photosites d'une matrice simplifiée, comparer avec les pixels affichés.
- Trace écrite : photosite ≠ pixel ; résolution capteur ≠ résolution image.

### Séance 2 — Du photosite au pixel : RVB et poids d'une image
- Dématriçage simplifié : 4 photosites (2 V, 1 B, 1 R) → 1 pixel couleur.
- Codage RVB : 3 octets = 24 bits ; 8 bits par composante (0–255) ; synthèse additive.
- Calcul : poids = largeur × hauteur × 3 octets (non compressé) ; conversions octets / Ko / Mo.
- Activité : calculateur de poids d'image ; mélange de couleurs RVB ; comparaison 12 Mpx / 48 Mpx.
- Trace écrite : définition, profondeur de couleur, poids théorique.

### Séance 3 — Les métadonnées EXIF : ce que la photo raconte sans le dire
- Ouvrir les propriétés d'une photo personnelle (ou fournie) : appareil, date, réglages, GPS.
- Activité : extraire les EXIF (Explorateur Windows, exiftool, visionneuse en ligne) et cartographier le lieu de prise de vue.
- Débat : partage en ligne, géolocalisation, droit à l'image, droit à l'oubli.
- Trace écrite : métadonnées = données sur les données ; risques et bonnes pratiques.

### Séance 4 — Formats et compression : pourquoi une photo pèse-t-elle si peu ?
- Comparer un même cliché en RAW, TIFF, PNG, JPEG (poids et qualité).
- Expérience : enregistrer une image à plusieurs taux de compression JPEG, observer les artefacts.
- Notion de compression **avec perte** / **sans perte**.
- Activité : tableau comparatif + calcul du taux de compression.
- Trace écrite : formats, usages, compromis qualité/poids.

### Séance 5 — Traiter une image par programme (Python + Pillow)
- Lire une image, accéder aux pixels, modifier les composantes RVB.
- Programmes guidés : niveaux de gris (moyenne RVB), négatif, extraction de contours par seuil.
- Variante sans code : GIMP / Photopea (courbes, luminosité, contraste, couleur).
- Trace écrite : un traitement d'image = une opération sur les pixels ; algorithme → programme → image.

### Séance 6 — Algorithmes, retouche et esprit critique
- Les algorithmes cachés de l'appareil : exposition, mise au point, stabilisation, HDR, panoramas, fusion, réduction du bruit.
- Retouche vs manipulation ; images générées par IA ; deepfakes.
- Activité finale : « Vrai / faux / IA » — analyser un corpus d'images et justifier.
- Bilan de séquence et évaluation.

## 5. Évaluation

- **Diagnostique** : nuage de mots « photo numérique » ; quiz vrai/faux.
- **Formative** : calculs de poids, lecture d'EXIF, programmes Python, tableau des formats.
- **Sommative** : QCM (10 questions) + exercice de calcul + analyse d'une image et de ses métadonnées + argumentation critique sur une image manipulée.
- **Compétences** : calculer, modéliser, programmer, rechercher l'information, argumenter, usage responsable.

## 6. Matériel et logiciels

- Ordinateurs avec Python 3 + **Pillow** (ou éditeur en ligne type Basthon/Capytale).
- **GIMP** ou **Photopea** (retouche libre).
- **exiftool**, visionneuse EXIF en ligne, ou l'explorateur de fichiers.
- Quelques photos fournies (libres de droits) + photos personnelles apportées par les élèves.
- Vidéoprojecteur, accès au MOOC SNT et aux capsules.

## 7. Différenciation et prolongements

- **Aide** : programmes Python à trous, fiches méthode RVB et calcul de poids.
- **Approfondissement** : TSL, extraction de contours par convolution, HDR, super-résolution.
- **Ouverture IA** : comment les algorithmes de débruitage et de fusion d'images préfigurent l'IA embarquée ; lien avec l'heure d'IA prévue à la rentrée 2027.
- **Interdisciplinarité** : physique (lumière, lentilles), arts plastiques (cadrage, couleur), documentation/EMI (source et manipulation des images), mathématiques (proportionnalité, puissances de 10).

## 8. Ressources

Voir le fichier `ressources.md` pour la liste complète et les liens.
