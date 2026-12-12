# Unity (Ville Techno)

Ce dossier est prévu pour le **projet Unity** (jeu 3D WebGL, responsive PC/tablette/téléphone).

## À faire (dans Unity Editor)
1. Créer un projet Unity **LTS** dans ce dossier (ou déplacer le projet ici) avec template **3D**.
2. Configurer **Build Settings → WebGL**.
3. Ajouter les scènes MVP : menu, quartier (jouable).
4. Implémenter : déplacement avatar, caméra, UI responsive, dialogues, inventaire léger (8 slots), options graphiques (Bas/Moyen/Haut, render scale, ombres, etc.).
5. Brancher l’API (`backend/`) : auth, sauvegarde, envoi `learning_events`.

## Conventions suggérées
- `Assets/Scripts/Core`, `Player`, `RPG`, `Missions`, `City`, `Networking`, `UI`
- Données de contenu (missions/dialogues) en ScriptableObjects ou JSON importé selon choix.

## Build WebGL (rappels)
- Cibles égales PC/mobile : prévoir **qualité réduite** et tests sur navigateurs mobiles.
- Penser en-têtes serveur pour chargement (gzip/brotli) et contraintes mémoire.