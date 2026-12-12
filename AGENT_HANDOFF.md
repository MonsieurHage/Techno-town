# Handoff agent (coordination via GitHub)

Ce fichier sert à coordonner le travail entre plusieurs personnes/agents en passant par le dépôt **GitHub** (`MonsieurHage/Techno-town`).  
Il n’existe **pas** de communication automatique entre agents OpenCode sur des machines différentes : tout passe par commits/push/pull + la lecture de ce fichier (et/ou des Issues).

## État actuel (résumé)
- Repo : https://github.com/MonsieurHage/Techno-town (branche `master`)
- Cadrage jeu **Ville Techno** (Technologie cycle 4) : voir `docs/GAME_DESIGN.md`, `docs/ARCHITECTURE.md`
- Checklist WebGL : `docs/UNITY_WEBGL_CHECKLIST.md`
- Backend squelette (Node/Fastify, TS) : `backend/` + `backend/migrations/001_init.sql` + `backend/.env.example`
- Dossier Unity prévu : `unity/` + `unity/README.md` + scripts C# MVP dans `unity/Assets/Scripts/...` (squelettes)
- Unity Hub a été installé sur une machine Windows (voir historique) ; **projet Unity non finalisé** tant que non créé/ouvert dans Unity Editor sur un PC avec Unity LTS + module **WebGL**.

## Rôle “lead” / “suiveur” (convention)
- **Lead** : met à jour ce fichier + crée des commits clairs + pousse sur `master` (ou une branche dédiée si vous préférez).
- **Suiveur** (autre PC/agent) : `git pull`, lit ce fichier, réalise les tâches, commit, push. Signale l’avancement en éditant ce fichier (section “Journal”) ou en ouvrant une Issue.

> Recommandation : utiliser des branches (`feat/...`) + Pull Request si plusieurs personnes, sinon commits directs sur `master` possible en petit groupe.

## Tâches proposées pour le “suiveur” (autre PC, Unity installé)
1. `git pull origin master`
2. Ouvrir **Unity Hub** → créer projet **3D** dans `unity/` (ou déplacer un projet existant dedans) avec une **Unity LTS**.
3. Installer/activer **WebGL Build Support**.
4. Suivre `unity/README.md` et `docs/UNITY_WEBGL_CHECKLIST.md`.
5. Créer les scènes MVP : **MainMenu** + **quartier** (1 zone), relier les scripts `Assets/Scripts/*`.
6. Ne pas committer `unity/Library/`, `unity/Temp/`, etc. (déjà ignorés dans `.gitignore`).

## Tâches backend (si Node installé sur une machine)
1. `cd backend`, `npm install`, copier `.env.example` → `.env`, ajuster `DATABASE_URL`.
2. Appliquer `backend/migrations/001_init.sql` sur Postgres.
3. Implémenter routes prioritaires (voir `docs/ARCHITECTURE.md`) : auth, `GET/PUT /save`, `POST /learning-events`.
4. Tester avec `npm run dev` puis documenter dans `backend/README.md` si besoin.

## Journal (à mettre à jour par celui qui travaille)
- _Exemple_ : `2026-03-24 — Suiveur A : projet Unity 6000.x créé dans unity/, scène MainMenu ajoutée (commit abc123).`

## Commandes Git utiles (après modifications)
```bash
git status
git add <fichiers>
git commit -m "type: message clair"
git pull --rebase origin master   # si d'autres ont poussé
git push origin master
```

## Ce qu’il ne faut pas faire
- Ne pas écrire de secrets (mots de passe, tokens) dans ce dépôt.
- Ne pas committer des builds Unity lourds ni des dossiers générés listés dans `.gitignore`.
