# Cross Media — site vitrine

Site web statique (HTML, CSS, JavaScript) pour une activité de **création de sites web
pour établissements scolaires privés catholiques sous contrat** et de **jeux / applications
pédagogiques sur mesure**.

Aucun framework, aucune compilation, aucune base de données : le dossier peut être déposé
tel quel chez n’importe quel hébergeur.

---

## 1. Voir le site

### Le plus simple
Double-cliquez sur `index.html`. Le site s’ouvre dans votre navigateur.

### Avec un serveur local (recommandé pour tester)
Dans le dossier du site :

```bash
python -m http.server 8000
```

Puis ouvrez <http://localhost:8000>.

> Le site fonctionne aussi en `file://`, mais un serveur local reproduit mieux les
> conditions réelles (chemins, polices, futur hébergement).

---

## 2. Contenu du dossier

```text
site-web-entreprise/
├── index.html               Accueil
├── sites-web.html           Offre « sites pour établissements »
├── applications.html        Jeux & applications + démo jouable
├── methode.html             Déroulé d’un projet en six étapes
├── tarifs.html              Formules, maintenance, options
├── contact.html             Formulaire et coordonnées
├── mentions-legales.html    Modèle à compléter (RGPD, accessibilité…)
├── README.md                Ce document
└── assets/
    ├── css/style.css        Tout le design (couleurs, typographie, responsive)
    ├── js/config.js         ⚠️ Nom, coordonnées, signature : à personnaliser
    ├── js/main.js           Menu mobile, filtres, animations, vidéo, formulaire
    ├── js/quiz.js           Démo « Quiz Éclair » (4 matières, 32 questions)
    ├── img/
    │   ├── favicon.svg      Icône du site (croix)
    │   ├── hero-poster.jpg  Image d’attente du fond d’accueil
    │   └── demo-poster.jpg  Image d’attente de la bande démo
    └── video/
        ├── hero-film.mp4    Fond d’accueil 1080p (17 s, sans son)
        ├── hero-film-720.mp4 Version allégée pour mobile
        ├── demo-1080.mp4    Fond de la bande démo 1080p (6 s, sans son)
        └── demo-720.mp4     Version allégée pour mobile
```

---

## 3. Personnalisation indispensable

### a. Nom et coordonnées

Ouvrez **`assets/js/config.js`** et remplacez :

| Clé | Rôle | Valeur actuelle |
|---|---|---|
| `brand` | Nom affiché dans le logo | `Cross` |
| `brandSuffix` | Mot sous le nom | `Media` |
| `brandFull` | Nom complet (pied de page, mentions) | `Cross Media` |
| `phone` | Téléphone | `00 00 00 00 00` |
| `email` | E-mail de contact | `contact@exemple.fr` |
| `address` / `postal` | Adresse | `Adresse à compléter` |
| `siret` | SIRET | `SIRET à compléter` |
| `hours`, `zone`, `response` | Horaires, zone, délai de réponse | valeurs par défaut |

Les valeurs sont injectées automatiquement partout dans le site (en-tête, contact, pied de
page, mentions légales).

> **Si le nom change encore :** les balises `<title>` et les descriptions contiennent
> « Cross Media ». Remplacez-les dans chaque fichier HTML (recherchez « Cross Media »).
> `main.js` adapte seulement le titre affiché, pas le référencement.

### b. Mentions légales

Dans `mentions-legales.html`, complétez tous les passages entre crochets : forme juridique,
siège, SIRET, RCS, TVA, responsable de publication, hébergeur, durées de conservation,
audit d’accessibilité. Le document est un **modèle** : faites-le relire si nécessaire.

### c. Tarifs

Les montants de `tarifs.html` sont **indicatifs** (HT). Ajustez-les à votre positionnement,
puis vérifiez la cohérence avec `sites-web.html` et `applications.html`.

### d. Les maquettes d’établissements

Les écoles, collèges et lycées présentés (« Sainte-Claire », « Saint-Exupéry »,
« Notre-Dame ») sont **fictifs** et signalés comme démonstrations. Remplacez-les par de
vraies références dès que vous en aurez, avec l’accord de vos clients.

### e. Fond vidéo de l’accueil

La première page affiche une **vidéo réaliste en boucle** de 17 secondes, sans son, qui
raconte en trois plans le quotidien d’un établissement :

1. des élèves qui jouent dans la cour ;
2. un crucifix doré, discret, en transition ;
3. des élèves qui travaillent devant un ordinateur.

Les plans sont séparés par des fondus au noir, et la vidéo commence et se termine sur du noir :
la boucle est donc invisible. Le voile bleu de lisibilité (`.hero-media::after`) reste au-dessus.

| Fichier | Usage |
|---|---|
| `assets/video/hero-film.mp4` | Version 1080p, chargée sur ordinateur |
| `assets/video/hero-film-720.mp4` | Version 720p allégée (2,2 Mo), chargée sur mobile ou en mode économie de données |
| `assets/img/hero-poster.jpg` | Image d’attente affichée avant le démarrage et pour `prefers-reduced-motion` |

Le chargement est piloté par `main.js` : la vidéo est muette, en lecture automatique, sans
contrôles (élément décoratif masqué aux lecteurs d’écran). Elle est mise en pause lorsque
l’onglet est caché ou que le héros sort de l’écran, et remplacée par l’image fixe si le
visiteur a demandé **moins de mouvement**.

**Remplacer par vos propres rushes.** Encodez un film muet de 10 à 20 secondes en MP4 H.264
avec des fondus au début et à la fin, puis écrasez les fichiers ci-dessus. Exemple avec
`ffmpeg` (à adapter aux dimensions de votre source) :

```bash
ffmpeg -i votre-film.mov -an -vf "scale=1920:1080,fps=25,fade=t=in:st=0:d=0.8,fade=t=out:st=16:d=0.8" \
  -c:v libx264 -preset slow -crf 22 -pix_fmt yuv420p -movflags +faststart assets/video/hero-film.mp4
ffmpeg -i assets/video/hero-film.mp4 -vf "scale=1280:720" -an -c:v libx264 -preset slow -crf 24 \
  -pix_fmt yuv420p -movflags +faststart assets/video/hero-film-720.mp4
ffmpeg -ss 2 -i assets/video/hero-film.mp4 -frames:v 1 -vf "scale=1600:900" -q:v 5 assets/img/hero-poster.jpg
```

Pour éviter une boucle brutale, gardez le dernier plan proche du premier (même lumière, même
cadrage) ou conservez les fondus. Si vous changez de nom de fichier, mettez à jour les attributs
`data-src` et `data-src-mobile` de la balise `<video>` dans `index.html`.

**Crédits.** Le fond de l’accueil utilise trois extraits de la banque **Pexels**, sous
[licence Pexels](https://www.pexels.com/license/) (usage gratuit, modification autorisée, aucune
attribution obligatoire) : « Kids playing on school campus outdoors » (40071751), « Golden
crucifix on ornate wall » (31763641) et « Children using a computer » (5892373). Si le site
devient commercial, conservez la référence de ces sources dans vos archives. Les anciennes
saynètes `hero-scene-1.svg` et `hero-scene-2.svg` ne sont plus chargées par l’accueil, mais
restent dans `assets/img/` comme secours illustré.

### f. Vidéo de la bande démo

La section « Un jeu pédagogique, ça se joue » (`index.html`) affiche elle aussi une **vidéo
réaliste en boucle**, intégrée au cadre bleu : des élèves travaillent sur un ordinateur
portable, avec les élèves à gauche et l’écran vers la droite. L’extrait est recadré et inversé
horizontalement (miroir) pour obtenir cette composition. Un voile dégradé
(`.demo-band-media::after`) garantit la lisibilité du titre et du bouton.

| Fichier | Usage |
|---|---|
| `assets/video/demo-1080.mp4` | Version 1080p (2,2 Mo), chargée sur ordinateur |
| `assets/video/demo-720.mp4` | Version 720p allégée (1,1 Mo), chargée sur mobile |
| `assets/img/demo-poster.jpg` | Image d’attente et secours pour `prefers-reduced-motion` |

Le fonctionnement est le même que pour l’accueil : chargement à l’approche de la section,
lecture muette, pause hors écran ou onglet caché, image fixe si le visiteur préfère moins de
mouvement. Pour remplacer la séquence, écrasez les fichiers ou modifiez les attributs
`data-src` et `data-src-mobile` de la balise `.demo-bg-video`. Source actuelle : « Students
working on a laptop in a classroom » (Pexels, 5200028).

---

## 4. Formulaire de contact

Le formulaire n’envoie rien à un serveur : il ouvre le logiciel de messagerie du visiteur
avec un message prérempli vers l’adresse définie dans `config.js`. C’est volontaire
(aucune donnée stockée, aucun spam, aucun RGPD lourd).

Pour recevoir les demandes sans passer par la messagerie du visiteur, remplacez ce
comportement par un service spécialisé :

- **Formspree**, **Basin**, **Getform** : ajoutez l’URL du service dans `action="..."`,
  retirez l’interception JavaScript de `main.js` (bloc « Formulaire de contact ») ;
- **Netlify Forms** : ajoutez `netlify` et `data-netlify="true"` au `<form>` si le site est
  hébergé chez Netlify ;
- ou un petit script PHP/Node côté hébergeur.

Pensez alors à mettre à jour la politique de données personnelles.

---

## 5. Polices et confidentialité

Le site charge **Cormorant Garamond** et **Inter** depuis Google Fonts. Pour éviter toute
requête vers un tiers (recommandé pour un site scolaire) :

1. téléchargez les fichiers `.woff2` sur Google Fonts ;
2. placez-les dans `assets/fonts/` ;
3. ajoutez les règles `@font-face` dans `style.css` ;
4. supprimez les balises `<link>` Google Fonts des fichiers HTML.

Les polices de secours (Georgia, system-ui) sont déjà prévues, le site reste lisible sans
connexion.

---

## 6. Mettre en ligne

Le site est 100 % statique. Trois options courantes :

1. **Hébergement mutualisé** (OVH, o2switch, Ionos…) : envoyez le contenu du dossier par FTP
   dans `www/` ou `public_html/`, activez le HTTPS.
2. **Netlify / Cloudflare Pages / Vercel** : glissez-déposez le dossier, le HTTPS est automatique.
3. **GitHub Pages** : poussez le dossier dans un dépôt, activez Pages.

Ensuite :

- configurez le nom de domaine (par exemple `cross-media.fr`) ;
- vérifiez que `index.html` est bien la page par défaut ;
- testez sur téléphone, tablette et ordinateur ;
- ajoutez une image de partage (`og:image`) si vous souhaitez de belles cartes sur les réseaux.

---

## 7. Checklist avant publication

- [ ] Nom de l’entreprise et signature validés
- [ ] Téléphone, e-mail, adresse et SIRET réels
- [ ] Titres et descriptions SEO de chaque page
- [ ] Tarifs relus et validés
- [ ] Mentions légales complétées (hébergeur inclus)
- [ ] Politique de données cohérente avec le formulaire utilisé
- [ ] Maquettes fictives remplacées ou clairement identifiées
- [ ] Test du menu mobile et du Quiz Éclair sur téléphone
- [ ] Vérification des liens (aucun `href="#"` mort)
- [ ] HTTPS actif et redirection HTTP → HTTPS
- [ ] Sauvegarde du dossier avant toute modification

---

## 8. Notes techniques

- **Aucune dépendance** : pas de jQuery, pas de framework CSS, pas de build.
- **Quiz Éclair** : 4 matières × 8 questions, 6 questions tirées au hasard par partie,
  25 secondes par question, explication après chaque réponse. Le meilleur score est stocké
  dans `localStorage` (`crossmedia-demo-best`), jamais transmis.
- **Accessibilité** : lien d’évitement, navigation clavier, contrastes, `aria-live` sur le jeu,
  respect de `prefers-reduced-motion`.
- **Compatibilité** : Chrome, Edge, Firefox, Safari récents (ordinateur et mobile).
  Les fonctionnalités modernes utilisées (`IntersectionObserver`, `backdrop-filter`,
  `aspect-ratio`) se dégradent proprement.
- **Impression** : une feuille de style dédiée masque la navigation et le décor.

---

## 9. Idées d’évolutions

- Remplacer les maquettes par un portfolio réel avec captures et témoignages.
- Ajouter une page « Références » et une page « Blog / ressources ».
- Ajouter des études de cas (contexte, besoin, solution, résultat).
- Proposer le téléchargement d’une plaquette PDF.
- Brancher un vrai outil de prise de rendez-vous (Calendly, Cal.com) sur la page contact.
- Enrichir le Quiz Éclair d’autres matières et d’un mode deux joueurs.

---

© Cross Media — modèle de site livré pour personnalisation. Les contenus, tarifs et
mentions légales doivent être adaptés avant toute mise en ligne publique.
