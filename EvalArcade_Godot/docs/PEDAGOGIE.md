# PÉDAGOGIE — ÉVAL'ARCADE

## 1. Objectif de formation

Le joueur est un enseignant face à une classe de 20 élèves. Il doit, douze fois, choisir
la décision professionnelle la plus juste. Chaque décision est immédiatement expliquée :
le jeu ne se contente pas de donner une note, il **rend formatif l'erreur elle-même**.
L'objectif est de faire émerger quatre réflexes :

1. distinguer les **fonctions** de l'évaluation (diagnostique, formative, sommative) ;
2. formuler un objectif avec un **verbe de Bloom** et un **indicateur observable** ;
3. construire une décision **équitable** et **différenciée** ;
4. interpréter les résultats pour **réguler** la suite de l'enseignement.

---

## 2. Les référentiels utilisés ("données validées")

| Référentiel | Utilisation dans le jeu | Fichier |
|---|---|---|
| **Taxonomie révisée de Bloom** — Anderson & Krathwohl (2001), 6 processus : mémoriser, comprendre, appliquer, analyser, évaluer, créer | Chaque situation est étiquetée d'un niveau ; le bilan affiche la couverture des 6 niveaux | `data/bloom.json` |
| **Référentiel de compétences professionnelles des métiers du professorat et de l'éducation** — arrêté du 1-7-2013 (BO n°30), complété en 2016 ; 14 compétences communes + 5 compétences propres aux professeurs | Chaque situation mobilise une ou plusieurs compétences ; la compétence pivot est **P5 « Évaluer les progrès et les acquisitions des élèves »** | `data/competences.json` |
| **L'évaluation en classe au service de l'apprentissage des élèves** (Eduscol) : prévention / régulation / attestation | Les trois fonctions de l'évaluation et les principes de feedback, d'équité et d'observabilité | `data/evaluation.json` |
| **Scriven (1967)**, puis **Bloom, Hastings & Madaus (1971)** | Distinction entre évaluation formative et sommative, et complémentarité des fonctions | `data/evaluation.json` |
| **Échelle à 4 niveaux du socle commun** (Eduscol, cycles 2 à 4) : maîtrise insuffisante / fragile / satisfaisante / très bonne maîtrise | Situation S09 et barres de maîtrise du bilan | `data/evaluation.json` |
| **Biggs (1996), alignement constructif** | Situation S08 : cohérence objectif / tâche / critère | `data/evaluation.json` |

URLs détaillées : [`SOURCES.md`](SOURCES.md) et écran **SOURCES VALIDÉES** dans le jeu.

> **Précision d'honnêteté** : les textes ci-dessus sont des référentiels publics et reconnus.
> Les situations, les élèves et les formulations du jeu sont une création pédagogique
> originale : elles ne constituent pas une certification officielle ni un contenu validé
> par le ministère. « Données validées » signifie ici : ancrées sur des cadres publiés,
> identifiés et cités, et non sur des opinions ou des recettes non sourcées.

---

## 3. Les 24 situations

| # | Titre | Bloom | Compétence(s) | Fonction | Principe | Élève concerné |
|---|---|---|---|---|---|---|
| S01 | Avant la séquence | Mémoriser | P5, C3 | Diagnostique | Indicateur observable | Malik |
| S02 | L'objectif d'évaluation | Évaluer | P5, P3 | Formative | Indicateur observable | Chloé |
| S03 | Critère observable | Analyser | P5, C3 | Formative | Indicateur observable | Amina |
| S04 | Le feedback | Évaluer | P5 | Formative | Feedback formatif | Léa |
| S05 | Interpréter les résultats | Analyser | P5, C3 | Sommative | Indicateur observable | Rayan |
| S06 | Un étayage adapté | Appliquer | P3, C4 | Formative | Feedback formatif | Noah |
| S07 | Équité dans la note | Appliquer | C4, P5 | Sommative | Équité et accessibilité | Nour |
| S08 | Alignement constructif | Créer | P3, P5 | Formative | Indicateur observable | Lucas |
| S09 | Échelle de maîtrise | Mémoriser | P5 | Sommative | Échelle à 4 niveaux | Adam |
| S10 | Métacognition | Créer | P5, C14 | Formative | Métacognition | Théo |
| S11 | Formatif ou sommatif ? | Comprendre | P5 | Sommative | Feedback formatif | Youssef |
| S12 | Le niveau de Bloom | Comprendre | P3, P1 | Formative | Indicateur observable | Gabriel |
| S13 | Feedback entre pairs | Analyser | P5, C3 | Formative | Feedback formatif | Inès |
| S14 | Critère ou préférence | Évaluer | P5 | Formative | Indicateur observable | Emma |
| S15 | Erreur à diagnostiquer | Analyser | P5, C3 | Diagnostique | Indicateur observable | Sofia |
| S16 | Compétences et moyenne | Évaluer | P5 | Sommative | Équité et accessibilité | Louis |
| S17 | Consigne accessible | Comprendre | P4, C4 | Formative | Équité et accessibilité | Alice |
| S18 | Auto-évaluation | Évaluer | P5, C14 | Formative | Métacognition | Jade |
| S19 | Trajectoire de maîtrise | Analyser | P5 | Sommative | Indicateur observable | Hugo |
| S20 | Le verbe comparer | Analyser | P3, P1 | Formative | Indicateur observable | Manon |
| S21 | Évaluer sans noter | Appliquer | P5 | Formative | Feedback formatif | Chloé |
| S22 | Transcrire dans le livret | Comprendre | P5, C12 | Sommative | Indicateur observable | Rayan |
| S23 | Analyser sa pratique | Évaluer | C14, P5 | Formative | Métacognition | Amina |
| S24 | Vérifier le transfert | Créer | P3, P5 | Sommative | Indicateur observable | Youssef |

Répartition : **24 situations**, tous les niveaux de Bloom représentés (mémoriser 2,
comprendre 4, appliquer 3, analyser 6, évaluer 6, créer 3), 3 fonctions d'évaluation
(diagnostique 2, formative 14, sommative 8), 8 compétences professionnelles mobilisées.
Les questions et les réponses sont mélangées à chaque partie ; la bonne réponse change
toujours de position d'une situation à la suivante. Chaque situation propose une seule
option optimale et trois **pièges pédagogiques fréquents** (notation sans feedback,
comparaison entre élèves, étiquetage global de l'élève, critères vagues, aménagement qui
abaisse l'exigence…).

---

## 4. Mécanique de feedback

Après chaque réponse, l'écran affiche :

1. le **verdict** (« Bonne décision ! » / « À revoir ensemble ») et les points ;
2. l'**explication courte** reliée au référentiel ;
3. en cas d'erreur, la **bonne réponse** et pourquoi le choix retenu n'aide pas ;
4. les **références** : niveau de Bloom, compétence, fonction de l'évaluation, source.

Cette structure traduit le principe même de l'évaluation formative : *information →
interprétation → action*. Le score n'est qu'un retour arcade ; l'objet d'apprentissage
est l'explication.

---

## 5. Exploitation en formation

- **Formation initiale (MEEF)** : la partie peut servir de temps de structuration après une
  séquence sur l'évaluation ; faire verbaliser le pourquoi de chaque bonne réponse.
- **Formation continue** : le bilan (écran + CSV exporté) fournit une photographie des
  réflexes de l'enseignant, à discuter en analyse de pratiques.
- **Difficulté** : Facile (30 s) privilégie la réflexion, Expert (12 s) la décision rapide.
  Le chronomètre peut être désactivé dans les paramètres.
- **Export CSV** : `user://resultats_evalarcade.csv` contient l'identifiant de la situation,
  l'élève concerné, le niveau de Bloom, les compétences, la réussite, les points, le temps
  et la question. Il permet un temps de structuration collectif en formation.

---

## 6. Limites connues

- Les 20 élèves sont fictifs : les profils sont des archétypes pédagogiques, pas des cas
  cliniques ni des données personnelles réelles.
- L'échelle à 4 niveaux affichée est celle du socle commun ; d'autres échelles (LSU premier
  degré, échelles locales) existent et sont également documentées dans `data/evaluation.json`.
- Le jeu ne prétend pas couvrir l'intégralité des 19 compétences du référentiel : il cible
  celles qui sont en lien direct avec l'évaluation et la régulation.
