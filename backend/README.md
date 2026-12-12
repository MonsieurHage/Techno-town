# Backend — Ville Techno (API)

## Stack proposée
- Node.js + TypeScript
- Fastify
- PostgreSQL
- Prisma (recommandé) ou migrations SQL manuelles (`migrations/`)

## Variables d’environnement (exemple)
Créer un `.env` (ne pas committer) :

- `DATABASE_URL=postgresql://USER:PASSWORD@HOST:5432/ville_techno`
- `JWT_ACCESS_SECRET=...`
- `JWT_REFRESH_SECRET=...`
- `ACCESS_TOKEN_TTL=15m`
- `REFRESH_TOKEN_TTL=30d`
- `PORT=3000`
- `CORS_ORIGINS=https://ton-site.fr`

## Lancer (après scaffold)
1. Installer dépendances
2. Appliquer migrations (`migrations/001_init.sql` ou Prisma migrate)
3. Démarrer le serveur

## Endpoints MVP
Voir `docs/ARCHITECTURE.md`.

## Notes RGPD
- Prévoir politique de confidentialité et consentement parental si public mineur selon usage (école/maison).
- Prévoir suppression de compte/données sur demande.