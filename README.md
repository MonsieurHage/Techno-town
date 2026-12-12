# Ville Techno (prototype)

Jeu pédagogique **Technologie cycle 4** : construction d’une ville en **3D (Unity WebGL)**, web **responsive** (PC/tablette/téléphone), **RPG marqué** (rôle **ingénieur·e**), **comptes + backend**, **répétition espacée**.

> Ce dépôt contient aussi d’autres projets historiques du workspace ; le périmètre **Ville Techno** est décrit ci-dessous.

## Périmètre Ville Techno
- `docs/GAME_DESIGN.md` — conception (boucles, règles, progression 5e→3e, MVP)
- `docs/ARCHITECTURE.md` — architecture Unity WebGL + API + données
- `backend/` — API Node.js/TypeScript (squelette) + `migrations/001_init.sql`
- `unity/` — dossier prévu pour le projet Unity (à initialiser dans Unity Editor)

## Démarrage backend (dev)
```bash
cd backend
npm install
# créer backend/.env (voir backend/README.md)
npm run dev
```

## Prochaines étapes
1. Créer le projet Unity dans `unity/` (LTS), build **WebGL**, scènes MVP.
2. Implémenter l’API (auth, save, learning events) selon `docs/ARCHITECTURE.md`.
3. Brancher client ↔ API + options graphiques + contrôles responsive.

## Repères
- Choix du niveau à l’entrée (**5e/4e/3e**), progression vers fin de **3e**.
- **Pas de combat violent** : défis/systèmes pédagogiques, dialogues, **inventaire léger**.
- BO cycle 4 confirmé (calendrier 3e à suivre selon éduscol).
