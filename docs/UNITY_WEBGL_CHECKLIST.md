# Unity WebGL — Checklist MVP (Ville Techno)

Objectif : build WebGL **responsive** (PC/tablette/téléphone), **3D réaliste détaillé** visé mais **jouable** en priorité, avec **options graphiques**.

## 1) Project Settings (général)
- **Company / Product** : à définir (ex. Ville Techno).
- **Version** : 0.1.0 (MVP).
- **Color Space** : **Linear** (recommandé si rendu réaliste); si soucis perf/mobile, tester **Gamma** (impact visuel) — documenter le choix.
- **Active Input Handling** : selon setup (Input System recommandé si manettes/tactile avancé ; sinon Input Manager legacy) — à standardiser tôt.

## 2) Player Settings → WebGL
### 2.1 Resolution and Presentation
- **Default Canvas Width/Height** : 1280x720 (base) ou laisser flexible.
- **Run In Background** : Off (sauf besoin).
- **WebGL Template** : `Default` au départ ; possibilité custom ensuite (loading, messages perf).

### 2.2 Publishing Settings (important perf/chargement)
- **Compression Format** : **Brotli** si serveur le supporte, sinon **Gzip**, sinon Disabled (dernier recours). Tester chargement réel.
- **Decompression Fallback** : On si besoin navigateurs anciens.
- **Name Files As Hashes** : On (cache).
- **Data Caching** : On.
- **Power Preference** : `High Performance` si option disponible (desktop) ; attention mobile.
- **Memory Size (MB)** : commencer à **512** ou **1024** selon build ; augmenter si crashs out-of-memory (surveiller). WebGL a des limites navigateur.
- **Exception Support** : `Explicitly Thrown Exceptions Only` (perf) sauf debug.
- **IL2CPP Code Generation** : `Faster runtime` si dispo (souvent meilleur) ou `Faster (smaller) builds` selon trade-off — tester.
- **Stack Trace** : None en release, Full en dev.

### 2.3 Other Settings
- **Color Space** : Linear (voir ci-dessus).
- **Auto Graphics API** : généralement **WebGL2** prioritaire ; désactiver WebGL1 sauf contrainte.
- **Managed Stripping Level** : `Minimal` au début, puis monter progressivement (`Low`/`Medium`) en testant (risque de casser réflexion/JSON si mal configuré).
- **Vertex Compression** : activer ce qui est utile (Mixed/Position/Normal/TexCoord) selon meshes.
- **Texture Compression Format** (plateformes) : privilégier formats adaptés au WebGL (ASTC/ETC2 selon support) via import settings.

## 3) Qualité (Quality Settings) + presets
Créer 3 niveaux logiques alignés au menu in-game :
- **Bas** : shadows Off ou Very Low, no/low post-process, render scale 0.6–0.75, LOD agressif, distance culling courte.
- **Moyen** : shadows Low/Medium, post-process léger (ou Off), render scale 0.8–0.9.
- **Haut** : shadows Medium (pas Ultra au début), post-process limité, render scale 1.0 (selon perf).

Règles :
- **Exposer dans le jeu** : preset + sliders/choix (Render Scale, Ombres, Post-process on/off, Distance d’affichage).
- Sauvegarder préférences (localStorage via plugin JS ou PlayerPrefs côté Unity, attention persistance WebGL).

## 4) Optimisations assets (dès le MVP)
- **LOD Group** sur personnages, véhicules, props majeurs.
- **Occlusion Culling** si scène statique complexe (tester bénéfice).
- **Lightmapping** (baked) préféré pour lumière statique réaliste quand possible ; limiter lumières temps réel dynamiques.
- **Textures** : power-of-two, compression adaptée, max size cohérente (ex. 1024/2048 selon usage), atlases pour UI/props répétés.
- **Meshes** : réduire polycount, éviter doublons, importer avec options correctes (Read/Write off sauf besoin).
- **Audio** : compression Vorbis, load type adapté (Decompress on load pour petits SFX, Streaming pour musique longue si besoin).

## 5) UI responsive
- Canvas **Screen Space - Overlay** ou Camera selon choix, **Canvas Scaler** : `Scale With Screen Size`, référence 1920x1080 (ou 1280x720), `Match` 0.5 (équilibre largeur/hauteur) à ajuster.
- Zones sûres (notches) si applicable (mobile) — prévoir padding.
- Boutons/touches tactiles suffisamment grands (min ~44px effectif).

## 6) Contrôles
- **PC** : WASD/ZQSD + souris (caméra), clic UI.
- **Mobile/tablette** : joystick virtuel (mouvement) + zone swipe/caméra + boutons UI; éviter texte trop petit.

## 7) Tests (obligatoires)
- Tester sur : Chrome/Edge desktop, Safari iOS (si possible), Chrome Android (si possible).
- Surveiller : temps de chargement, mémoire, FPS ressenti, chauffe. Garder un **build “Bas”** comme référence jouable.
- Outils : Profiler Unity (édition), et logs navigateur (console) pour erreurs WebGL.

## 8) Sécurité/chargement
- Servir avec **gzip/brotli** et bons headers (MIME `.wasm`, `.data`, `.framework.js`).
- Si threads/SharedArrayBuffer envisagés plus tard : headers COOP/COEP — **hors MVP** sauf besoin explicite.

## 9) MVP Ville Techno — scope perf
- **1 quartier** compact, peu de NPC simultanés, éclairage majoritairement baked, 2–3 missions.
- Objectif : **30 fps** cible sur milieu de gamme desktop; mobile = “jouable” avec preset Bas/Moyen selon device.