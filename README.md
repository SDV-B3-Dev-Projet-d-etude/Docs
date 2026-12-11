# Plateforme de trading — Documentation de conception

Projet d'étude B3 Développeur — Sup de Vinci Nantes (2026-2027).

Plateforme de trading construite autour de MetaTrader 5, avec copy trading, analyse de compte et bots de trading. Le but à terme est de créer un broker en argent réel ; la **V1** est la première livraison, en **comptes démo uniquement**. Les documents et les diagrammes couvrent le **produit complet** : ce qui ne concerne que le produit complet est signalé (blanc en pointillés, mention «complet» ou note).

## Cahiers des charges

| Document | Contenu |
| --- | --- |
| [Cahier des charges — Développement](cahiers-des-charges/Cahier_des_charges_Developpement.pdf) | Exigences fonctionnelles, architecture applicative, données, API, déploiement, scénarios de séquence, livrables de conception |
| [Cahier des charges — Réseau et infrastructure](cahiers-des-charges/Cahier_des_charges_Reseau_Infrastructure.pdf) | Zones réseau, adressage, flux, serveurs, sécurité, supervision |
| [Cahier des charges commun](cahiers-des-charges/Cahier_des_charges_commun.pdf) | Vision, acteurs, exigences résumées, organisation des deux équipes, planning |

## Dossier technique d'architecture

| Document | Contenu |
| --- | --- |
| [DTAC](DTAC.md) ([version PDF](DTAC.pdf)) | Introduction et glossaire, exigences et contraintes, conception fonctionnelle (cas détaillés, séquences, écrans), conception technique (architecture, API, données, choix technologiques), déploiement, sécurité (droits, RGPD, OWASP), qualité (tests, recette, conventions, installation), risques et points ouverts |
| [Contrat d'API (OpenAPI 3.1)](api/openapi.yaml) | Routes REST `/api/v1`, schémas, codes d'erreur et canal WebSocket `/ws/v1` ; il fait foi pour les noms de routes |
| [Dictionnaire de données](annexes/dictionnaire-de-donnees.md) | Chaque colonne des 21 tables : type, contraintes, description |
| [Script SQL](annexes/schema.sql) | Création de la base sur PostgreSQL 16 (version indicative, avant les migrations de l'ORM) |
| [Maquettes](maquettes/) | Les 5 écrans clés de la V1 en image ; source sur [Figma](https://www.figma.com/design/Ct1kY8jBIe6XzHIAOYgca2) |

## Diagrammes UML (Mermaid)

Les diagrammes s'affichent directement sur GitHub. Chaque élément renvoie aux exigences du cahier des charges de développement (AUTH-01, TRD-03, CPY-05…).

| # | Diagramme | Fichier |
| --- | --- | --- |
| 1 | Cas d'utilisation général | [01-cas-utilisation-general.md](diagrammes/01-cas-utilisation-general.md) |
| 2 | Cas détaillé — S'inscrire et se connecter (TOTP) | [02-cas-detaille-inscription.md](diagrammes/02-cas-detaille-inscription.md) |
| 3 | Cas détaillé — Analyser l'état de ses comptes | [03-cas-detaille-analyse-comptes.md](diagrammes/03-cas-detaille-analyse-comptes.md) |
| 4 | Cas détaillé — Passer et gérer des ordres | [04-cas-detaille-ordres.md](diagrammes/04-cas-detaille-ordres.md) |
| 5 | Cas détaillé — Publier son profil de fournisseur | [05-cas-detaille-profil-fournisseur.md](diagrammes/05-cas-detaille-profil-fournisseur.md) |
| 6 | Cas détaillé — Suspendre un compte, une copie ou un bot | [06-cas-detaille-suspension.md](diagrammes/06-cas-detaille-suspension.md) |
| 7 | Activités — Copy trading et bot de trading | [07-activites.md](diagrammes/07-activites.md) |
| 8 | États-transitions — Copie ou bot | [08-etats-transitions.md](diagrammes/08-etats-transitions.md) |
| 9 | Séquences S3 et S4 — Copy trading et bot de trading | [09-sequence.md](diagrammes/09-sequence.md) |
| 10 | Classes | [10-classes.md](diagrammes/10-classes.md) |
| 11 | MLD (modèle logique de données) | [11-mld.md](diagrammes/11-mld.md) |
| 12 | Déploiement | [12-deploiement.md](diagrammes/12-deploiement.md) |
| 13 | Séquence S1 — Inscription et première connexion avec TOTP | [13-sequence-s1-inscription.md](diagrammes/13-sequence-s1-inscription.md) |
| 14 | Séquence S2 — Passer un ordre et suivre la position | [14-sequence-s2-ordre.md](diagrammes/14-sequence-s2-ordre.md) |
| 15 | Séquence S5 — Suspension par un administrateur | [15-sequence-s5-suspension.md](diagrammes/15-sequence-s5-suspension.md) |
| 16 | Séquence S6 — Dépôt et retrait (produit complet) | [16-sequence-s6-depot-retrait.md](diagrammes/16-sequence-s6-depot-retrait.md) |
| 17 | MCD (modèle conceptuel de données, Merise) | [17-mcd.md](diagrammes/17-mcd.md) |

Dans les diagrammes de séquence, chaque message envoyé à un objet est une méthode du diagramme de classes.

## Validation

Chaque nouveau diagramme ou modification passe par une **pull request** : l'enseignant la relit, commente si besoin, puis l'approuve.
