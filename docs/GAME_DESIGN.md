# Ville Techno — Conception (Cycle 4, Technologie)

## 1) Vision
- Jeu de **construction d’une ville** en **3D réaliste détaillé** (ambitieux), jouable **en ligne dans le navigateur** (site web **responsive** PC / tablette / téléphone).
- **RPG marqué** : le joueur **se déplace en avatar dans la ville** pour rencontrer des PNJ, recevoir des **missions d’apprentissage** (dialogues), gérer un **inventaire léger**, et faire évoluer la ville par ses décisions.
- Public : **collège, cycle 4 (Technologie)**. Choix du **niveau à l’entrée (5e / 4e / 3e)** puis progression vers la **fin de 3e** (logique spiralaire BO). **Répétition espacée** intégrée.

## 2) Sources et cadrage pédagogique (BO)
- Programme **Technologie cycle 4** (BO MENJ 29/02/2024, annexe). Repères : **3 thèmes**, **9 compétences**, progressivité annuelle **5e/4e/3e**, logique spiralaire.  
- Éduscol indique : programme 2024 applicable **5e et 4e** ; **3e (nouveau programme)** en vigueur **rentrée 2026-2027** (l’ancien BO 2020 reste pour 3e jusqu’à fin 2025-2026) — à suivre pour le contenu 3e.
- Chaque mission = **1 objectif pédagogique clair**, mécanique **organique** (choix/conséquences), **feedback immédiat**, itération. Pas d’exercices “plaqués”.

## 3) Rôle du joueur
- **Rôle** : **ingénieur·e** de la ville (mission d’utilité publique). Tu explores la ville, diagnoses des problèmes, proposes/conçois des solutions techno, aides les habitants/services municipaux.
- Ton : sérieux ludique, accessible, pas héroïque violent.

## 4) Combat (choix arrêté)
- **Pas de combat violent**. “Défis” = **épreuves/systèmes** en lien techno :
  - diagnostic sous contraintes (temps/ressources simulées), stabilisation d’un réseau, résolution d’incidents, arbitrages,
  - mini-défis de procédure/choix (réussite = appliquer bonnes démarches), jamais bagarre.
- Option future possible : scénarios “menace” non violente (panne généralisée, cyber-situation simulée pédagogique) résolus par méthodologie techno — à valider pédagogique.

## 5) Dialogue
- Dialogues avec **PNJ** (maire adjoint·e, technicien·nes, riverains, responsables de service) pour :
  - donner le contexte (besoin, contraintes),
  - fournir indices graduels,
  - débriefer après mission (ce qui est appris, lien objectif).
- Stockage simple des répliques (arborescence/étapes) côté client + contenu piloté par données si possible.

## 6) Inventaire léger
- Inventaire **limité** (ex. **8 slots** au MVP) pour objets utiles aux missions :
  - pièces/composants simples, documents techniques, “cartes solution”, ressources abstraites (ex. “budget points”, “temps intervention”) selon mission.
- Utilisation contextuelle (dans UI mission / atelier / dialogue). Pas de loot RPG lourd, pas d’économie complexe au MVP.

## 7) Boucle de jeu (core)
1. **Exploration** de la ville (déplacement avatar, points d’intérêt).
2. **Prise de mission** (PNJ / panneau / alerte) avec **objectif unique** annoncé clairement.
3. **Investigation / choix** (dialogues, inspection, sélection dans inventaire, paramètres/assemblages selon niveau).
4. **Test / mise en œuvre** avec **feedback immédiat** (état système, indicateurs, conséquences visibles en ville).
5. **Itération** jusqu’à réussite partielle/totale.
6. **Débrief** court + récompenses ludiques (déblocages, accès nouveaux lieux/missions) + enregistrement progression.

## 8) Construction de ville (rôle du joueur)
- La ville **évolue** selon les décisions : réparations, améliorations, choix de solutions (énergie, mobilité, bâtiments, services) avec conséquences (fonctionnement, impact, coût abstrait, robustesse).
- Le joueur **ne “place” pas librement** tout au début : progression par **missions et déblocages** (pour rester aligné pédagogie et périmètre). Édition libre limitée possible plus tard.

## 9) Progression pédagogique
- **Entrée** : choix du **niveau (5e / 4e / 3e)**.
- **Parcours** : progression jusqu’à **fin de 3e** (spirale). Si entrée en 4e/3e, **rappels espacés** des prérequis utiles intégrés.
- **Répétition espacée** (obligatoire) :
  - suivi par **objectif/compétence BO** (maîtrise estimée),
  - réactivations planifiées via **micro-missions**, incidents ville, défis courts dans de **nouveaux contextes** (pas répétition brute),
  - intervalles adaptatifs simples au MVP (paliers), puis algorithme plus fin ensuite.

## 10) Adaptation (apprentissage adaptatif)
- Observe : erreurs types, indices utilisés, temps, échecs répétés.
- Ajuste : **indices graduels**, variantes de contraintes, sous-étapes de remédiation intégrées, accélération si maîtrise.
- Règle : erreur = **informative** (feedback clair, leviers d’action).

## 11) Cibles techniques
- **Client** : **Unity** (3D), export **WebGL**, site web **responsive**.
- **Rendu** : **3D réaliste détaillé** (ambitieux). Prévoir **options graphiques** (au minimum : Bas / Moyen / Haut) + réglages clés (résolution de rendu/scaling, qualité ombres, post-process léger ou désactivable, distance d’affichage) pour viser jouabilité sur PC et mobiles/tablettes.
- **Contraintes assumées** : WebGL + mobile + réalisme = optimisations requises (LOD, compression textures, atlasing, streaming/chargement par zones, budgets draw calls). Priorité d’arbitrage à définir en prod : **reste jouable** avant “max visuel” sur devices faibles.
- **Backend** : comptes + API + base de données (auth, profil, sauvegarde progression/état ville, journal d’apprentissage pour adaptation et répétition espacée). Hébergement à choisir (proposition à fournir).

## 12) MVP proposé (cadré)
- **Niveau de départ** : **5e** (à valider), parcours conçu pour étendre ensuite 4e puis 3e.
- **Contenu** : **1 quartier** de ville jouable, **3 missions d’apprentissage** (1 objectif BO clair chacune), **PNJ + dialogues**, **inventaire léger (8 slots)**, **1 type de défi “système”** (pas violent) démontrant la boucle.
- **Backend MVP** : inscription/connexion, sauvegarde (profil, missions, inventaire minimal, état quartier), enregistrement événements (succès/échec, indices, temps) pour adaptation simple + planification répétition espacée basique.
- **UX** : options graphiques dans le menu, chargement avec écran/indicateur, contrôles adaptés PC (clavier/souris) et tactile (déplacement/caméra/UI).

## 13) Hors périmètre MVP (exemples)
- Ville entière, tous niveaux 5e/4e/3e complets.
- Édition libre complète de la ville.
- Multijoueur/coop.
- Système économique complexe.
- Combat au sens ludique violent.

## 14) Risques principaux
- Performance WebGL sur mobiles milieu/bas de gamme avec visuel réaliste.
- Poids des assets et temps de chargement.
- Scope (RPG + ville + pédagogie + online) → discipline de découpage.
- RGPD mineurs (comptes, données) à cadrer légalement (politique, consentement selon contexte école/maison).
