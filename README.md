# Ville Techno (prototype)

Jeu pédagogique **Technologie cycle 4** : construction d’une ville en 3D (Unity WebGL, cible web responsive), RPG marqué (ingénieur·e en ville), comptes + backend, répétition espacée.

## Contenu du repo (initial)
- `docs/GAME_DESIGN.md` — conception (rôle, boucles, règles combat/dialogue/inventaire, progression, MVP)
- `docs/ARCHITECTURE.md` — architecture client Unity WebGL + backend
- `backend/` — API Node.js/TypeScript (squelette) + migrations SQL MVP
- `unity/` — dossier prévu pour le projet Unity (à créer/importer dans Unity Editor)

## Démarrage backend (dev)
```bash
cd backend
npm install
cp .env.example .env  # à créer
npm run dev
```

Voir `backend/README.md` et `backend/migrations/001_init.sql`.

## Prochaines étapes suggérées
1. Initialiser un projet **Unity** dans `unity/` (version LTS recommandée), configurer build **WebGL**, scènes MVP (menu, quartier).
2. Implémenter API (auth, save, learning-events) selon `docs/ARCHITECTURE.md`.
3. Brancher client Unity ↔ API (auth + sauvegarde + logs).

## Notes
- Cibles égales PC/tablette/téléphone (responsive) avec **options graphiques**.
- Pas de combat violent : défis/systèmes pédagogiques.
- BO confirmé (cycle 4) ; contenu 3e à aligner selon calendrier éduscol.
