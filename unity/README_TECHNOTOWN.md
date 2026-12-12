# Techno-Town — notes de mise en place (MVP)

## Ouvrir le projet
1. Ouvrir Unity Hub, ajouter le dossier `unity/` (Unity 6000.7.0f1 recommandé).
2. Laisser l'import des assets se terminer (les modèles Kenney `.glb` seront importés automatiquement).
3. Ouvrir la scène `Assets/Scenes/MainMenu.unity` puis lancer Play.

## Contrôles (MVP)
- Déplacement : ZQSD / WASD (ou flèches)
- Regarder : clic droit souris maintenu + bouger
- Interagir avec un PNJ / station : **E** (quand le prompt s'affiche)
- Inventaire : **I**
- Menu / options graphiques : **Echap**

## Scènes
- `Assets/Scenes/MainMenu.unity` : menu (nom, niveau 5e/4e/3e, continuer/nouvelle partie).
- `Assets/Scenes/Quartier_MVP.unity` : quartier jouable (bootstrap runtime qui construit le quartier, PNJ, missions, HUD).

Les bootstraps runtime (`RuntimeSceneLoader`) créent aussi automatiquement le contenu si une scène vide est ouverte.

## Contenu MVP
- 1 quartier (Ville-Basse), 3 missions (niveau 5e, 1 objectif BO clair chacune), 3 PNJ, dialogues, inventaire 8 slots.
- M1 "Le lampadaire en panne" (Léa) : fonction d'usage + chaîne d'énergie (alimenter/distribuer/convertir/transmettre).
- M2 "Le point de collecte déborde" (Malik) : besoin/contraintes/propriétés des matériaux + choix de solution.
- M3 "Carrefour sécurisé" (Nora) : chaîne d'information (acquérir/traiter/communiquer).

## Sauvegarde
- Sauvegarde locale (PlayerPrefs JSON) : profil, missions, inventaire, drapeaux ville, révisions espacées.
- Menu principal : "Réinitialiser sauvegarde" efface la progression.

## Assets
- Code du jeu : `Assets/Scripts/TechnoTown/`
- Assets externes gratuits (CC0) : `Assets/External/Kenney/` (voir `CREDITS.md`).
- Les modèles Kenney sont utilisés pour l'habillage du quartier (quand présents en éditeur) ; le gameplay repose sur des primitives pour rester robuste.

## Build WebGL
- Menu Unity : `TechnoTown > Build WebGL (local)` (sortie `Builds/WebGL`).
- Workflow CI : `.github/workflows/unity-webgl.yml` (nécessite secrets Unity).

## Backend (à brancher ensuite)
Le dossier `backend/` (racine du repo) contient le squelette API (auth/save/learning-events). Le client Unity est prêt côté structure de données (SaveData/MissionProgress) pour un futur branchement.
