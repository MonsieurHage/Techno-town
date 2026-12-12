# Architecture — Ville Techno

## 1) Vue d’ensemble
- **Client (jeu)** : **Unity** (3D réaliste détaillé), build **WebGL**, embarqué dans un **site web responsive** (HTML/CSS/JS).
- **Backend** : API HTTP(s) + base de données pour **comptes**, **profil**, **sauvegarde progression/état**, **journal d’apprentissage** (adaptation + répétition espacée).
- **Objectif** : jouable sur **PC, tablette, téléphone** (cibles égales) via navigateur, avec **options graphiques**.

## 2) Client Unity (WebGL)
### 2.1 Structure recommandée (projet Unity)
- `Assets/`
  - `Scenes/` (Boot, MainMenu, City_Quartier_MVP, MissionScenes si besoin)
  - `Scripts/`
    - `Core/` (App boot, settings, feature flags)
    - `Networking/` (API client, auth token, retry)
    - `Player/` (mouvement avatar, caméra, interactions)
    - `RPG/` (dialogues, quêtes, inventaire léger)
    - `Missions/` (états mission, objectifs, feedback UI)
    - `City/` (état quartier, spawn, événements visuels)
    - `Adaptation/` (envoi événements, récupération paramètres difficulté)
    - `UI/` (menus, options graphiques, HUD, inventaire, dialogue)
  - `Prefabs/`, `Art/`, `Audio/`, `Data/` (ScriptableObjects pour missions/dialogues/config)

### 2.2 Options graphiques (obligatoires)
Menu options avec presets + réglages fins :
- **Preset** : Bas / Moyen / Haut (par défaut : Moyen, détecté au premier lancement selon device si possible).
- Réglages :
  - **Render Scale** (ex. 0.6 / 0.8 / 1.0)
  - **Qualité ombres** (Off / Low / Medium)
  - **Anti-aliasing** (Off / FXAA léger)
  - **Post-processing** (Off sur Bas, limité sur Moyen/Haut)
  - **Distance d’affichage** / culling agressif
  - **VSync** optionnel (selon navigateur)
- Stockage local des préférences + sync optionnelle côté compte.

### 2.3 Communication Web <-> Unity
- Chargement page : écran de chargement, progression de téléchargement build WebGL.
- JS “bridge” minimal pour :
  - passer un **token auth** (si stocké côté web) à Unity au boot,
  - ouvrir/fermer panneaux web si besoin (RGPD, CGU) — optionnel.
- Unity appelle l’API via `UnityWebRequest` (HTTPS).

### 2.4 Contrôles (responsive)
- **PC** : clavier (ZQSD/WASD) + souris (caméra/orbite ou suivi) + clic UI.
- **Tablette/téléphone** : joystick virtuel + zone caméra tactile + boutons UI adaptés (taille, safe area).
- Détection input device + adaptation UI dynamique.

### 2.5 Performances (lignes directrices)
- Scenes découpées par **zones/quartiers** (chargement additif si nécessaire).
- **LOD** sur meshes, **occlusion culling** si pertinent.
- Textures compressées (ASTC/ETC2 selon plateforme cible via pipeline), atlases.
- Limiter lumières temps réel, préférer baked lighting quand possible (selon style réaliste détaillé) ou lighting mixte optimisé.
- Budgets à définir tôt (polycount, draw calls, mémoire). Tester régulièrement sur appareils cibles.

## 3) Backend (proposition)
### 3.1 Stack recommandée (pragmatique)
- **Node.js + TypeScript + Fastify** (ou Express) pour API REST.
- **PostgreSQL** pour données relationnelles.
- **Prisma** (ORM) ou SQL brut (migrations versionnées).
- Auth : **email + mot de passe** (hash Argon2/bcrypt), **JWT access** court + **refresh token** (stockage sécurisé côté client : mémoire + refresh httpOnly cookie possible si même domaine ; sinon stratégie adaptée WebGL).
- Hébergement : conteneur (Docker) sur un cloud (ex. Fly.io, Render, Railway, VPS) — à choisir selon budget. HTTPS obligatoire.

> Alternative viable : Supabase/Firebase si tu veux accélérer (auth + DB) — mais à valider (coûts, contraintes RGPD, personnalisation logs pédagogiques). Le schéma ci-dessous reste portable.

### 3.2 Responsabilités API
- Authentification / comptes
- Profil joueur (niveau choisi, avatar, préférences)
- Sauvegarde : progression missions, inventaire léger, état du quartier (données JSON structurées)
- Journal d’apprentissage : événements (mission_start, hint_used, fail, success, time_spent, error_tags) pour **adaptation** et **répétition espacée**
- Récupération de “plans” de réactivation (prochaine micro-mission recommandée) — MVP simple possible (règles serveur basiques)

### 3.3 Principes de données
- Séparer **données de contenu** (missions, dialogues) du **client** au départ possible en JSON local ; plus tard CMS/admin.
- Côté joueur : tout est **par `user_id`**.
- Versionner les schémas de sauvegarde (`save_version`) pour migrations.

## 4) Schéma de base de données (MVP)
Voir `backend/migrations/001_init.sql` (créé dans ce repo).

Tables principales :
- `users` (compte)
- `user_profiles` (niveau choisi, affichage)
- `saves` (état global sauvegarde, JSON + version)
- `learning_events` (journal)
- `spaced_reviews` (plan de réactivation simplifié)

## 5) Endpoints API (MVP proposé)
- `POST /auth/register` { email, password, displayName?, birthYear? (optionnel) }
- `POST /auth/login` { email, password } -> { accessToken, refreshToken, user }
- `POST /auth/refresh`
- `POST /auth/logout`
- `GET /me` (profil)
- `PATCH /me` { chosenLevel? }
- `GET /save` -> sauvegarde
- `PUT /save` { saveVersion, payloadJson } -> sauvegarde
- `POST /learning-events` { events: [...] }
- `GET /spaced-reviews/due` -> liste des réactivations dues (MVP)

## 6) Sécurité & RGPD (à cadrer)
- Mots de passe hashés (Argon2id recommandé).
- HTTPS, rate limiting, validation stricte des entrées.
- Minimisation des données. Pour **mineurs** : prévoir mention légale, politique de confidentialité, et mécanisme de consentement parental selon le contexte (école/foyer) — **à faire valider juridiquement**.
- Droit à l’effacement : endpoint/process de suppression de compte + données associées.

## 7) Déploiement (suggestion)
- `web/` : site statique (landing + page jeu) servant le build Unity WebGL.
- `backend/` : service API.
- Stockage build WebGL : même domaine ou CDN ; attention en-têtes (gzip/br, COOP/COEP si requis par Unity WebGL selon version) pour performance et threads si activés.

## 8) Évolutions après MVP
- CMS/éditeur de missions et dialogues.
- Spaced repetition plus fine (SM-2 adapté ou règles pédagogiques dédiées).
- Tableau de bord enseignant (opt-in, agrégats anonymisés).
- Découpage multi-quartiers + streaming.