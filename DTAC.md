<div class="cover" align="center">

<p><img src="images/logo-sup-de-vinci.png" alt="Logo de Sup de Vinci" width="170"/></p>

<p class="cover-school">Sup de Vinci — Campus de Nantes<br/>Bachelor Développeur Web — 3e année (B3)<br/>Projet d'étude 2026-2027</p>

# Dossier technique d'architecture et de conception (DTAC) — Plateforme de trading

<p class="cover-sub"><strong>Plateforme de trading, de copy trading et de bots construite sur MetaTrader 5</strong><br/>Version 1 — comptes de démonstration</p>

<p class="cover-version">Version 1.4 — 11 décembre 2026<br/>Statut : relue et validée par l'équipe DEV, soumise à l'enseignant</p>

<p class="cover-team"><strong>Rédaction :</strong> Sulayman Canteau, Product Owner<br/><strong>Équipe DEV :</strong> Sulayman Canteau, Lucas Molendi, Primaël Adjovi, Esther Kodo, Paul Desplanques<br/><strong>Équipe SRC (serveurs et réseau) :</strong> Yanick Mbaihingabe, Camelia Djenid, Mohamed Elemin, Mathis Tomassini</p>

<p class="cover-note">Plateforme de démonstration — projet étudiant — aucun argent réel</p>

</div>

<div class="page-break"></div>

## Fiche du document

| | |
| --- | --- |
| Titre | Dossier technique d'architecture et de conception (DTAC) — Plateforme de trading |
| Référence | DTAC-PT-V1 |
| Projet | Projet d'étude B3 Développeur Web — Sup de Vinci Nantes (2026-2027) |
| Produit | Plateforme de trading construite sur MetaTrader 5 : trading, copy trading, analyse de compte, bots de trading. Nom de travail utilisé dans les maquettes : *Lumen Trade* (nom et logo inventés) |
| Version | 1.4 |
| Date | 11/12/2026 |
| Statut | Relue et validée par l'équipe DEV ; soumise à l'enseignant dans la pull request n°2 |
| Rédaction | Sulayman Canteau (Product Owner), avec les contributions de l'équipe DEV (voir le suivi des contributions) |
| Diffusion | Interne au projet : enseignant, jury, équipes DEV et SRC |
| Dépôt | [SDV-B3-Dev-Projet-d-etude/Docs](https://github.com/SDV-B3-Dev-Projet-d-etude/Docs), fichier `DTAC.md` ; version PDF : [`DTAC.pdf`](DTAC.pdf), régénérée à chaque version |
| Langue | Documentation en français ; noms techniques (classes, tables, routes, code) en anglais |

### Liste de diffusion

| Destinataire | Rôle dans le projet | Usage du document |
| --- | --- | --- |
| Enseignant référent | Encadrant du projet d'étude | Relecture et validation (pull request n°2) |
| Jury de soutenance | Évaluation | Lecture avant la soutenance |
| Équipe DEV | Conception et développement de l'application | Référence pendant le développement |
| Équipe SRC | Serveurs, réseau, serveur MT5 | Ce qu'elle doit héberger, ouvrir et superviser (sections 4.4, 5 et 6) |

### Validation

| Rôle | Nom | Date | Décision |
| --- | --- | --- | --- |
| Rédacteur, Product Owner | Sulayman Canteau | 11/12/2026 | Rédigé |
| Relecture des séquences et des risques | Lucas Molendi | 11/12/2026 | Validé |
| Relecture des cas d'utilisation détaillés | Primaël Adjovi, Esther Kodo | 11/12/2026 | Validé |
| Relecture du déploiement et de l'API | Paul Desplanques | 11/12/2026 | Validé |
| Équipe DEV (revue collective) | Toute l'équipe | 11/12/2026 | Validé |
| Enseignant référent | — | — | En attente |

## Historique des versions

| Version | Date | Auteur | Modifications |
| --- | --- | --- | --- |
| 0.1 | 11/12/2026 | Sulayman Canteau | Première rédaction : architecture, composants, cas détaillés, séquences S1 à S6, sécurité, supervision |
| 0.2 | 11/12/2026 | Sulayman Canteau, Paul Desplanques | Contrat d'API OpenAPI 1.1.0 et diagramme de déploiement de Paul ; séquences renumérotées de 13 à 16 |
| 0.3 | 11/12/2026 | Sulayman Canteau, Lucas Molendi | Plan en 9 parties ; glossaire, exigences, contraintes, écrans, C4, MCD, dictionnaire de données, script SQL, choix technologiques, matrice des droits, RGPD, OWASP, cahier de recette, conventions, installation ; matrice des risques de Lucas |
| 0.4 | 11/12/2026 | Sulayman Canteau, Lucas Molendi | Fusion des corrections de Lucas : séquences S3 et S4 (401/403, 422, contrôle de risque, redémarrage, commission mensuelle), diagramme de classes (clés d'idempotence, SL/TP en %, `AccountRole`) ; script SQL et dictionnaire alignés |
| 0.5 | 11/12/2026 | Sulayman Canteau, Primaël Adjovi, Esther Kodo | Cas détaillés : fiches d'Esther (S'inscrire, Publier son profil de fournisseur, Suspendre) et de Primaël (Analyser l'état de ses comptes) relues et intégrées ; fiches « Se connecter » et « Passer et gérer des ordres » proposées |
| 0.6 | 11/12/2026 | Sulayman Canteau, Lucas Molendi | Relecture de Lucas : nommage en anglais partout (classes, séquences, MCD, MLD, SQL), `name` et `status` des comptes, historique des mandats (0..*, un seul actif), idempotence et SL/TP dans le MLD, lien commission–transaction, types PostgreSQL dans le MLD, `stop` / `stopBySystem` uniformisés, double validation d'un retrait détaillée, `modifyPosition` renvoie `OrderResult` ; OpenAPI 1.1.1 de Paul |
| 0.7 | 11/12/2026 | Sulayman Canteau | Maquettes Figma des 5 écrans clés (section 3.5, dossier `maquettes/`) |
| 0.8 | 11/12/2026 | Sulayman Canteau | Cas détaillés validés par Esther Kodo et Primaël Adjovi ; routes de dépôt et de retrait signalées comme hors OpenAPI V1 |
| 1.0 | 11/12/2026 | Équipe DEV | Version relue et validée par l'équipe : ORM TypeORM, navigateur Chrome, profil fournisseur publié seulement avec des statistiques, matrice des risques validée par Lucas Molendi, maquettes validées |
| 1.1 | 11/12/2026 | Sulayman Canteau | Partie introductive complète : page de garde, fiche du document, diffusion et validation, sommaire détaillé, contexte, organisation et objectifs mesurables, périmètre inclus et exclu, hypothèses, glossaire métier, technique et des sigles, documents de référence et normes |
| 1.2 | 11/12/2026 | Équipe DEV | Pont MT5 écrit en Rust au lieu de C# / .NET 8 (décision de l'équipe) : choix technologiques, décision D3, composants, déploiement, tests, conventions et installation mis à jour ; point ouvert 13 ajouté ; logo de Sup de Vinci sur la page de garde |
| 1.3 | 11/12/2026 | Sulayman Canteau, Paul Desplanques | Suite aux retours sur le projet : authentification du WebSocket par le premier message (plus de jeton dans l'URL, fermeture `4401` à l'expiration), compteurs de la limite de débit partagés dans Redis, journaux techniques et journal d'audit distingués (5.4), liens directs vers les séquences S3 et S4 |
| 1.4 | 11/12/2026 | Sulayman Canteau, Paul Desplanques | Relecture de Paul : version PDF autonome (diagrammes, dictionnaire, script SQL, routes de l'API et adresses en ligne reproduits en annexes A à K, liens du texte vers ces annexes), maquettes placées sans pages à moitié vides, encadré de la section 7.5 corrigé |

## Suivi des contributions

Toutes les parties sont rédigées et relues par l'équipe DEV. Seule la procédure d'installation (7.5) attend la création du dépôt de code ; les points qui dépendent de l'équipe SRC sont listés en 8.2.

| Partie | Responsable | État |
| --- | --- | --- |
| [3.2 Cas d'utilisation détaillés](#32-cas-dutilisation-détaillés) | Primaël Adjovi, Esther Kodo | Intégré et validé : 6 fiches relues et validées par leurs auteurs |
| [3.3 Diagrammes de séquence](#33-diagrammes-de-séquence) | Lucas Molendi | Relus par Lucas ; ses corrections sont intégrées (v0.6) |
| [3.5 Écrans et maquettes](#35-écrans-et-maquettes) | Sulayman Canteau | Intégré et validé : 5 maquettes Figma |
| [4.5 API REST et temps réel](#45-api-rest-et-temps-réel) | Paul Desplanques | Intégré (OpenAPI 1.1.1) |
| [5.1 Diagramme de déploiement](#51-diagramme-de-déploiement) | Paul Desplanques | Intégré |
| [8.1 Matrice des risques du projet](#81-matrice-des-risques-du-projet) | Lucas Molendi | Intégré et validé par Lucas Molendi |
| Toutes les autres parties | Sulayman Canteau | Rédigé et relu par l'équipe |

## Sommaire

- [1. Introduction](#1-introduction)
   - [1.1 Objet du document](#11-objet-du-document)
   - [1.2 Contexte et objectifs](#12-contexte-et-objectifs)
   - [1.3 Périmètre](#13-périmètre)
   - [1.4 Glossaire](#14-glossaire)
   - [1.5 Documents de référence](#15-documents-de-référence)
- [2. Besoins et exigences](#2-besoins-et-exigences)
   - [2.1 Exigences fonctionnelles](#21-exigences-fonctionnelles)
   - [2.2 Exigences non fonctionnelles](#22-exigences-non-fonctionnelles)
   - [2.3 Contraintes](#23-contraintes)
- [3. Conception fonctionnelle](#3-conception-fonctionnelle)
   - [3.1 Acteurs et cas d'utilisation](#31-acteurs-et-cas-dutilisation)
   - [3.2 Cas d'utilisation détaillés](#32-cas-dutilisation-détaillés)
   - [3.3 Diagrammes de séquence](#33-diagrammes-de-séquence)
   - [3.4 Activités et cycle de vie d'une copie ou d'un bot](#34-activités-et-cycle-de-vie-dune-copie-ou-dun-bot)
   - [3.5 Écrans et maquettes](#35-écrans-et-maquettes)
- [4. Conception technique](#4-conception-technique)
   - [4.1 Architecture applicative](#41-architecture-applicative)
   - [4.2 Schéma C4 : contexte et conteneurs](#42-schéma-c4--contexte-et-conteneurs)
   - [4.3 Composants applicatifs](#43-composants-applicatifs)
   - [4.4 Communications entre composants](#44-communications-entre-composants)
   - [4.5 API REST et temps réel](#45-api-rest-et-temps-réel)
   - [4.6 Modèle objet](#46-modèle-objet)
   - [4.7 Modèle de données](#47-modèle-de-données)
   - [4.8 Choix technologiques](#48-choix-technologiques)
   - [4.9 Décisions d'architecture](#49-décisions-darchitecture)
- [5. Infrastructure et déploiement](#5-infrastructure-et-déploiement)
   - [5.1 Diagramme de déploiement](#51-diagramme-de-déploiement)
   - [5.2 Environnements](#52-environnements)
   - [5.3 Pipeline CI/CD](#53-pipeline-cicd)
   - [5.4 Supervision, journaux et sauvegardes](#54-supervision-journaux-et-sauvegardes)
- [6. Sécurité](#6-sécurité)
   - [6.1 Authentification et autorisations](#61-authentification-et-autorisations)
   - [6.2 Matrice des droits](#62-matrice-des-droits)
   - [6.3 Protection des données et secrets](#63-protection-des-données-et-secrets)
   - [6.4 RGPD](#64-rgpd)
   - [6.5 Analyse des risques OWASP Top 10](#65-analyse-des-risques-owasp-top-10)
- [7. Qualité et maintenance](#7-qualité-et-maintenance)
   - [7.1 Stratégie de tests](#71-stratégie-de-tests)
   - [7.2 Cahier de recette](#72-cahier-de-recette)
   - [7.3 Conventions de code](#73-conventions-de-code)
   - [7.4 Gestion de versions et revues de code](#74-gestion-de-versions-et-revues-de-code)
   - [7.5 Installation et mise à jour](#75-installation-et-mise-à-jour)
- [8. Risques et points ouverts](#8-risques-et-points-ouverts)
   - [8.1 Matrice des risques du projet](#81-matrice-des-risques-du-projet)
   - [8.2 Points ouverts](#82-points-ouverts)
- [9. Annexes](#9-annexes)

---

## 1. Introduction

### 1.1 Objet du document

Le cahier des charges dit **quoi** construire ; ce dossier dit **comment** l'équipe DEV le construit : conception fonctionnelle, architecture, données, API, déploiement, sécurité, qualité et risques. Il ne recopie pas les exigences : il y renvoie par leur identifiant (AUTH-01, TRD-03, CPY-05…).

Il sert de référence unique pendant le développement : une décision de conception qui n'y figure pas n'est pas prise. Toute modification passe par une pull request relue par l'équipe et donne lieu à une nouvelle ligne dans l'historique des versions.

| Lecteur | Ce qu'il y cherche | Parties utiles |
| --- | --- | --- |
| Enseignant, jury | La démarche de conception et sa cohérence avec le cahier des charges | 1, 2, 3, 4, 8 |
| Équipe DEV | Comment développer chaque fonctionnalité : écrans, API, classes, tables, séquences, règles | 3, 4, 7 |
| Équipe SRC | Ce qu'il faut héberger, ouvrir et superviser : conteneurs, ports, flux, variables, sauvegardes | 4.4, 5, 6 |

**Conventions de lecture**

- Les identifiants entre parenthèses (AUTH-01, CPY-05, S3, R07…) renvoient aux exigences du cahier des charges, aux scénarios S1 à S6 et aux tests de recette R01 à R12.
- Ce qui ne concerne que le produit complet en argent réel est marqué **«complet»** et dessiné en blanc pointillé dans les diagrammes ; le reste est la V1, en bleu.
- Les encadrés **En attente** signalent ce qui dépend d'un élément pas encore disponible.
- Le texte est en français ; les noms techniques (classes, attributs, tables, routes, variables) sont en anglais, comme dans le code.

### 1.2 Contexte et objectifs

#### 1.2.1 Contexte

Le projet crée une plateforme de trading en ligne sur le modèle des plateformes de courtiers comme Vantage : les clients tradent eux-mêmes (forex, or, indices, crypto), copient automatiquement des traders expérimentés, analysent leurs comptes et confient un compte à des bots. Le nom et le logo de la plateforme sont inventés ; aucun élément d'un courtier existant n'est repris.

À terme, le but est de créer un **broker** : une société qui ouvre des comptes de trading à ses clients et transmet leurs ordres au marché. En argent réel, c'est une activité réglementée (agrément de prestataire de services d'investissement, règles ESMA, anti-blanchiment). Le projet commence donc par une **V1 en comptes démo** : les prix sont réels, l'argent est fictif, et aucun agrément n'est nécessaire.

Le moteur de trading est **MetaTrader 5**, le logiciel utilisé par la plupart des brokers : il tient les comptes et les soldes et exécute les ordres. MT4 a été écarté le 6 novembre 2026, car sa licence serveur n'est plus vendue aux nouveaux brokers. La plateforme développée par l'équipe DEV ajoute autour de MT5 ce qu'il ne fait pas : l'inscription sécurisée, l'interface web, la copie entre comptes, l'analyse, les bots, les notifications et le back-office.

#### 1.2.2 Organisation du projet

Deux équipes travaillent en parallèle, chacune avec son cahier des charges ; un cahier commun fixe la vision et les règles partagées. Un point d'avancement hebdomadaire réunit un référent de chaque équipe, et le travail est suivi dans un Jira commun.

| Équipe | Responsabilité | Livre à l'autre équipe |
| --- | --- | --- |
| **DEV** (5 personnes) | Application web, services, API, pont vers MT5, copy trading, analyse, bots | Images Docker, `docker-compose.yml`, migrations, export du realm Keycloak, `.env.example`, routes `/health` et `/metrics`, liste des ports et des flux |
| **SRC** (4 personnes) | Réseau, pare-feu, VPN, serveurs, serveur MT5, hébergement, supervision, sauvegardes | Serveur MT5 et identifiants API Manager, Keycloak, PostgreSQL et Redis, environnements de recette et de démonstration, secrets injectés |

| Membre de l'équipe DEV | Rôle dans ce dossier |
| --- | --- |
| Sulayman Canteau | Product Owner ; rédaction du DTAC, maquettes, modèle objet et données |
| Lucas Molendi | Diagrammes de séquence, matrice des risques, relecture du modèle |
| Primaël Adjovi | Cas d'utilisation détaillés (analyse de compte) |
| Esther Kodo | Cas d'utilisation détaillés (inscription, profil fournisseur, suspension) |
| Paul Desplanques | Diagramme de déploiement, contrat d'API OpenAPI |

#### 1.2.3 Objectifs de la V1

La V1 est la première livraison, présentée en soutenance. Chaque objectif a un critère mesurable, vérifié par un test du [cahier de recette](#72-cahier-de-recette).

| N° | Objectif | Critère de réussite | Recette |
| --- | --- | --- | --- |
| O1 | Un visiteur s'inscrit en HTTPS avec double authentification, ouvre un compte démo et trade l'or (XAUUSD) | Inscription, TOTP, compte à 10 000 € et ordre exécuté en moins de 1 s | R01 |
| O2 | Le trader voit les prix et son résultat en temps réel | Prix et P&L mis à jour en moins de 1 s, sans recharger la page | R02 |
| O3 | Le trader copie un fournisseur de stratégie | Ouverture et clôture répliquées en moins de 1 s | R03 |
| O4 | Le trader analyse ses comptes | Courbe d'équité, drawdown, taux de réussite et profit factor justes sur un jeu de trades connu | R04 |
| O5 | Le trader confie un compte à un bot, qui reste sous contrôle | Le bot passe des ordres et s'arrête seul à sa perte maximale journalière | R05 |
| O6 | L'administrateur suit la plateforme et suspend un compte, une copie ou un bot | Suspension appliquée sur MT5, copies et bots arrêtés, trace dans l'audit | R09 |
| O7 | La plateforme tient la charge et les pannes | 50 utilisateurs, 10 bots et 20 copies sans erreur ; reprise en moins d'une minute | R06, R10, R11 |
| O8 | La qualité est prouvée | API documentée, CI verte, aucun ordre en double, accessibilité AA du terminal | R07, R08, R12 |
| O9 | L'architecture accueille le produit complet en argent réel sans être réécrite | Classes et tables «complet» déjà prévues dans le modèle, accès à MT5 par l'interface unique `Mt5Gateway` (sections 4.6 et 4.7) | Revue de conception |

Le projet a aussi des objectifs de formation : mener une conception complète (UML, Merise, C4, API), travailler en équipe avec des revues de code et un suivi Agile dans Jira, et coordonner deux équipes par des livrables d'interface clairs.

#### 1.2.4 Planning

La V1 se fait en quatre phases communes aux deux équipes ; chacune démarre quand la précédente est validée par les deux référents. Les dates restent à fixer avec l'équipe SRC (point ouvert, section 8.2).

| Phase | Contenu côté DEV | Ce dossier |
| --- | --- | --- |
| 1. Cadrage | Cahiers des charges validés, choix des outils, dépôt et CI en place, accès MT5 de test | Rédigé et validé (v1.0) |
| 2. Fondations | Keycloak branché, comptes démo, flux de prix, trading | Sert de référence |
| 3. Fonctionnalités | Analyse de compte, copy trading, bots, back-office, notifications | Sert de référence |
| 4. Recette et soutenance | Tests de charge, de panne et de recette, documentation, démonstration | Cahier de recette (7.2) |

Après la V1, le produit complet est livré en cinq lots : identité et comptes réels, argent, copy trading réel, conformité et production, applications mobiles.

### 1.3 Périmètre

#### 1.3.1 Ce qui est inclus dans la V1

| Module | Inclus en V1 (comptes démo) | Exigences |
| --- | --- | --- |
| Authentification | Inscription par e-mail via Keycloak, TOTP obligatoire, rôles, blocage après 5 échecs, suppression du compte | AUTH-01 à 05 |
| Comptes | Jusqu'à 5 comptes démo MT5 à 10 000 €, solde réinitialisable, leviers 30:1 (forex majeur) et 20:1 (or), historique et export CSV | CPT-01 à 03 |
| Trading | Ordres au marché, limite et stop, SL/TP, clôture totale ou partielle, marge et P&L en temps réel, stop-out, graphique | TRD-01 à 04, TRD-06 |
| Prix | XAUUSD en temps réel par WebSocket, même prix pour tous, bougies M1 à MN, marché fermé signalé | PRX-03 à 08 |
| Copy trading | Profil fournisseur, catalogue, copie proportionnelle ou en lot fixe, perte maximale, commission simulée | CPY-01 à 07 |
| Analyse de compte | Tableau de bord, courbe d'équité, drawdown, taux de réussite, profit factor, comparaison de comptes | ANA-01 à 05 |
| Bots | Catalogue d'au moins 2 bots internes, paramètres, perte maximale journalière, journal, redémarrage | BOT-01 à 06 |
| Notifications | In-app et e-mail : ordre exécuté, marge, nouvel appareil, copie ou bot arrêté ; préférences | NOT-01, NOT-02 |
| Back-office | Utilisateurs, symboles, spreads, leviers, suspensions, journal d'audit | DEV-BO-01 |
| Information | Mention « Plateforme de démonstration — projet étudiant — aucun argent réel » sur chaque page | — |

#### 1.3.2 Ce qui est prévu pour le produit complet «complet»

Ces fonctions sont **conçues** dans ce dossier (classes, tables, séquences) pour que la V1 n'ait pas à être réécrite, mais **pas développées** en V1 :

- comptes réels en EUR ou USD, KYC, questionnaire d'adéquation, filtrage des sanctions et des PPE ;
- dépôts et retraits par carte et SEPA, avec double validation des retraits ;
- mandat de copie signé et commission versée chaque mois (high-water mark) ;
- contrôle de risque avant envoi des ordres, limites d'exposition, journal d'audit inaltérable 5 ans, relevés mensuels ;
- applications mobiles iOS et Android, notifications push.

#### 1.3.3 Ce qui est exclu

| Exclu | Raison | Qui s'en charge |
| --- | --- | --- |
| Argent réel, paiements, KYC en V1 | Activité réglementée, hors du cadre d'un projet étudiant | Produit complet, après avis d'un avocat spécialisé |
| Agrément de prestataire de services d'investissement, démarches ACPR et AMF | Démarche juridique, pas de conception logicielle | Hors projet |
| Installation des serveurs, du réseau, du pare-feu, du VPN et du serveur MT5 | Responsabilité de l'autre équipe | Équipe SRC (son cahier des charges) |
| Applications mobiles natives en V1 | Le web responsive couvre la V1 | Produit complet, lot 5 |
| Autres navigateurs que Google Chrome | Décision de l'équipe du 11/12/2026 | — |
| Bots écrits ou importés par les utilisateurs | La V1 ne propose que les bots du catalogue interne | — |
| Symboles autres que XAUUSD en V1 | Un seul symbole suffit à démontrer la chaîne complète | Produit complet |

#### 1.3.4 Hypothèses et dépendances

- L'équipe SRC fournit un serveur MT5 de démonstration et les identifiants de l'API Manager ; en attendant, l'équipe DEV développe sur MetaApi et sur un faux MT5 (`FakeMt5Gateway`).
- Le serveur MT5 reste la source de vérité des soldes et des positions : aucune opération n'est validée tant qu'elle n'y est pas écrite.
- L'hébergement est le réseau de l'école (hyperviseur Hyper-V administré par l'équipe SRC), sans budget : les outils retenus sont gratuits ou open source.
- Les dates des phases sont fixées avec l'équipe SRC ; les points encore ouverts sont listés en 8.2.

### 1.4 Glossaire

#### 1.4.1 Termes métier

| Terme | Définition |
| --- | --- |
| Appel de marge, stop-out | Alerte quand le niveau de marge baisse ; clôture forcée des positions quand il devient trop bas (50 % de la marge requise selon l'ESMA) |
| Bot de trading | Programme qui passe des ordres selon une stratégie, avec une perte maximale journalière |
| Broker (courtier) | Intermédiaire qui ouvre des comptes de trading à ses clients et exécute leurs ordres |
| Commission simulée | En V1, commission du fournisseur calculée et affichée mais jamais versée |
| Compte démo / réel | Compte avec argent fictif (V1) ou argent réel («complet») |
| Copy trading | Réplication automatique des ordres d'un trader (fournisseur) sur le compte d'un autre (copieur) |
| Copie proportionnelle / lot fixe | Volume copié en proportion du capital du copieur / volume fixe choisi par le copieur |
| Drawdown maximal | Plus forte baisse de l'équité depuis un sommet |
| Équité | Solde + résultat des positions ouvertes |
| Fournisseur, copieur | Trader qui publie son compte pour être copié ; trader qui le copie |
| High-water mark | Plus haut d'équité déjà commissionné : le fournisseur n'est payé que sur les nouveaux gains |
| Levier | Multiplicateur de l'exposition par rapport à la marge : 30:1 sur le forex majeur, 20:1 sur l'or |
| Lot, volume | Unité de taille d'un ordre |
| Mandat de copie | Contrat signé par lequel le copieur autorise la copie sur un compte réel «complet» |
| Marge, niveau de marge | Somme bloquée pour tenir les positions ; rapport entre l'équité et la marge utilisée |
| Ordre au marché / limite / stop | Exécution immédiate / à un prix plus favorable / au franchissement d'un prix |
| Perte maximale | Seuil de perte au-delà duquel une copie ou un bot est arrêté automatiquement |
| Position, deal | Position : exposition ouverte sur un symbole ; deal : opération exécutée par MT5 |
| Profit factor | Gains bruts divisés par pertes brutes |
| Questionnaire d'adéquation | Questionnaire qui vérifie que le produit convient au client «complet» |
| Spread | Écart entre le prix d'achat et le prix de vente |
| Stop Loss, Take Profit | Clôture automatique à perte ; clôture automatique à gain |
| Taux de réussite | Part des positions clôturées gagnantes |
| Trailing stop | Stop Loss qui suit le prix quand il évolue favorablement |
| XAUUSD | Cours de l'once d'or en dollars, symbole proposé en V1 |

#### 1.4.2 Termes techniques

| Terme | Définition |
| --- | --- |
| API Manager | Bibliothèque Windows de MT5 qui permet à un programme de piloter le serveur (créer des comptes, passer des ordres) |
| Hypertable | Table TimescaleDB découpée par période, optimisée pour les séries temporelles |
| Idempotence | Une requête rejouée produit le même résultat qu'une seule : un double clic ne crée pas deux positions |
| Jeton (JWT) | Preuve d'identité signée, envoyée à chaque requête |
| MetaApi | Service en ligne qui donne accès à des comptes MT5 de démonstration ; utilisé en développement |
| MetaTrader 5 (MT5) | Logiciel de trading utilisé par les brokers : il tient les comptes, les soldes et exécute les ordres |
| OpenAPI | Format standard de description d'une API REST |
| Pont MT5 (mt5-gateway) | Notre service écrit en Rust, seul composant autorisé à parler au serveur MT5, derrière l'interface `Mt5Gateway` |
| Realm Keycloak | Espace de configuration de Keycloak : utilisateurs, rôles, clients, règles de connexion |
| Redis Streams | Journal d'événements de Redis, utilisé entre les services |
| Reverse proxy | Serveur frontal (Nginx) qui reçoit le trafic d'Internet et le transmet à l'application |
| WebSocket | Connexion permanente qui pousse les prix et les mises à jour vers le navigateur |
| p95 | 95e centile : 95 % des mesures sont sous ce seuil |

#### 1.4.3 Sigles et abréviations

| Sigle | Signification |
| --- | --- |
| ACPR | Autorité de contrôle prudentiel et de résolution (agrément des prestataires financiers) |
| AMF | Autorité des marchés financiers |
| API | Application Programming Interface : interface entre deux programmes |
| C4 | Modèle de schémas d'architecture en 4 niveaux : contexte, conteneurs, composants, code |
| CFD | Contract for Difference : contrat financier sur la variation d'un prix |
| CI/CD | Intégration et déploiement continus : tests et livraison automatiques à chaque modification |
| CSV | Fichier de données tabulaires séparées par des virgules |
| DEV, SRC | Équipe développement ; équipe serveurs et réseau |
| DMZ | Zone réseau exposée à Internet, séparée du réseau interne |
| DORA | Règlement européen sur la résilience opérationnelle numérique du secteur financier |
| DTAC | Dossier technique d'architecture et de conception (ce document) |
| DTO | Data Transfer Object : objet qui décrit les données d'une requête ou d'une réponse |
| ESMA | Autorité européenne des marchés financiers, qui fixe notamment les leviers maximaux |
| HSTS | HTTP Strict Transport Security : impose HTTPS au navigateur |
| HTTPS, TLS | HTTP chiffré ; protocole de chiffrement utilisé (TLS 1.2 minimum) |
| JWT | JSON Web Token |
| KYC | Know Your Customer : vérification de l'identité du client «complet» |
| MCD, MLD | Modèle conceptuel et modèle logique de données (méthode Merise) |
| MT5 | MetaTrader 5 |
| OIDC | OpenID Connect : protocole standard de connexion |
| ORM | Object-Relational Mapping : bibliothèque qui relie les classes aux tables (TypeORM) |
| OWASP | Open Worldwide Application Security Project : référentiel de sécurité des applications web |
| P&L | Profit and Loss : gain ou perte |
| PKCE | Proof Key for Code Exchange : extension qui protège l'échange du code de connexion |
| PO | Product Owner |
| PPE | Personne politiquement exposée, contrôlée lors du KYC |
| PSP | Prestataire de services de paiement «complet» |
| RGPD | Règlement général sur la protection des données |
| SEPA | Espace unique de paiement en euros (virements) «complet» |
| SL, TP | Stop Loss, Take Profit |
| TOTP | Time-based One-Time Password : code à usage unique généré toutes les 30 secondes |
| UML | Unified Modeling Language : notation des diagrammes de cas, séquences, classes, états |
| VLAN, VPN | Réseau virtuel séparé ; accès chiffré au réseau interne |
| VM | Machine virtuelle |
| WAF | Web Application Firewall : pare-feu applicatif «complet» |
| WSS | WebSocket sécurisé (chiffré par TLS) |

### 1.5 Documents de référence

#### 1.5.1 Documents du projet

| Réf. | Document | Version, date | Rôle pour ce dossier |
| --- | --- | --- | --- |
| DR-01 | [Cahier des charges commun](cahiers-des-charges/Cahier_des_charges_commun.pdf) | 30/11/2026 | Vision, acteurs, périmètre par version, organisation des deux équipes, planning, critères d'acceptation |
| DR-02 | [Cahier des charges — Développement](cahiers-des-charges/Cahier_des_charges_Developpement.pdf) | 30/11/2026 | Exigences identifiées et priorisées, architecture cible, API, écrans, scénarios S1 à S6, déploiement |
| DR-03 | [Cahier des charges — Réseau et infrastructure](cahiers-des-charges/Cahier_des_charges_Reseau_Infrastructure.pdf) | 30/11/2026 | Zones, adressage, matrice des flux, supervision, sauvegardes (équipe SRC) |
| DR-04 | [Contrat d'API — OpenAPI 3.1](api/openapi.yaml) | 1.1.1 | Routes, schémas, codes d'erreur, canal WebSocket |
| DR-05 | [Diagrammes UML et Merise](README.md#diagrammes-uml-mermaid) | Dépôt, branche `revue` | Cas d'utilisation, activités, états, séquences, classes, MCD, MLD, déploiement |
| DR-06 | [Dictionnaire de données](annexes/dictionnaire-de-donnees.md) et [script SQL](annexes/schema.sql) | 21 tables | Tables, colonnes, types, contraintes |
| DR-07 | [Maquettes Figma](https://www.figma.com/design/Ct1kY8jBIe6XzHIAOYgca2) et [exports PNG](maquettes/README.md) | 5 écrans | Écrans clés de la V1 |
| DR-08 | Jira commun du projet (tickets KAN) | — | Suivi des tâches et des sprints |

#### 1.5.2 Normes et standards

| Réf. | Norme ou standard | Usage dans ce dossier |
| --- | --- | --- |
| NR-01 | UML 2.5 (OMG) | Diagrammes de cas d'utilisation, d'activités, d'états, de séquence, de classes, de déploiement |
| NR-02 | Méthode Merise | MCD et MLD |
| NR-03 | Modèle C4 | Schémas de contexte et de conteneurs (4.2) |
| NR-04 | OpenAPI Specification 3.1 | Description de l'API REST |
| NR-05 | RFC 9457 — Problem Details for HTTP APIs | Format des réponses d'erreur (`application/problem+json`) |
| NR-06 | RFC 6455 — WebSocket | Diffusion des prix et des mises à jour |
| NR-07 | OpenID Connect Core 1.0, RFC 6749 (OAuth 2.0), RFC 7636 (PKCE) | Connexion par Keycloak |
| NR-08 | RFC 6238 — TOTP | Double authentification |
| NR-09 | RFC 8446 (TLS 1.3) et TLS 1.2 | Chiffrement des échanges |
| NR-10 | OWASP Top 10 (2021) | Analyse des risques de sécurité (section 6) |
| NR-11 | RGPD — règlement (UE) 2016/679 | Données personnelles (6.4) |
| NR-12 | WCAG 2.1, niveau AA | Accessibilité (contraste, clavier) |
| NR-13 | Règles de l'ESMA sur les CFD pour les clients particuliers | Leviers maximaux, stop-out à 50 %, protection contre le solde négatif |
| NR-14 | Règlement (UE) 2022/2554 — DORA «complet» | Résilience informatique du produit complet |
| NR-15 | Conventional Commits 1.0, Semantic Versioning 2.0 | Messages de commit et numéros de version (7.4) |

## 2. Besoins et exigences

### 2.1 Exigences fonctionnelles

Les exigences détaillées sont dans le [cahier des charges de développement](cahiers-des-charges/Cahier_des_charges_Developpement.pdf). Priorités : **P1** indispensable à la soutenance, **P2** attendu en V1, **P3** si le temps le permet.

| Module | Exigences | Contenu |
| --- | --- | --- |
| Authentification | AUTH-01 à 05, DEV-AUTH-01 à 03 | Inscription par Keycloak, TOTP obligatoire, rôles, blocage après échecs, suppression du compte |
| Comptes | CPT-01 à 03, DEV-CPT-01 ; «complet» CPT-04 | Comptes démo MT5 à 10 000 €, levier par groupe, historique et export CSV |
| Trading | TRD-01 à 04, TRD-06, DEV-TRD-01/02 | Ordres, SL/TP, clôture, marge en temps réel, stop-out, graphique, idempotence |
| Prix | PRX-03 à 08 | Diffusion en temps réel, bougies M1 à MN, XAUUSD, marché fermé |
| Copy trading | CPY-01 à 07 | Profil fournisseur, catalogue, copie, arrêt sur perte max, commission simulée ; «complet» mandat et commission versée |
| Analyse | ANA-01 à 05, DEV-ANA-01 | Tableau de bord, statistiques, comparaison, instantanés chaque minute |
| Bots | BOT-01 à 06, DEV-BOT-01 | Catalogue, instances, journal, perte max, redémarrage ; «complet» comptes réels |
| Notifications | NOT-01, NOT-02 | In-app et e-mail, préférences |
| Back-office | DEV-BO-01 | Utilisateurs, symboles, suspensions, audit |
| «complet» Conformité et argent | KYC-01 à 03, DEV-PAY-01/02, DEV-RSK-01, DEV-REG-01/02 | KYC, paiements, contrôle de risque, audit 5 ans, relevés |

### 2.2 Exigences non fonctionnelles

| Domaine | Cible V1 | Comment on la vérifie |
| --- | --- | --- |
| Performance | Ordre exécuté en moins de 1 s, réplication d'une copie en moins de 1 s, prix affiché moins de 1 s après MT5 (p95) | Métriques Prometheus (section 5.4) |
| Charge | 50 utilisateurs, 10 bots et 20 copies en même temps, sans erreur | Test k6 |
| Disponibilité | Services sans état en 2 instances, reprise en moins d'une minute | Test de panne |
| Sécurité | HTTPS partout (TLS 1.2 minimum), HSTS, TOTP obligatoire, OWASP Top 10 | Section 6, scans en CI, test d'intrusion SRC |
| RGPD | Minimal : seul l'e-mail est collecté, mots de passe chez Keycloak, suppression du compte sur demande | Section 6.4 |
| Accessibilité | Contraste AA, ticket d'ordre utilisable au clavier, gains et pertes signalés par + et − et pas seulement par la couleur | Audit axe / Lighthouse en recette |
| Responsive | Écrans de 360 px (mobile) à 1440 px (bureau), thème sombre | Tests Playwright sur 2 tailles d'écran |
| Compatibilité | Google Chrome, deux dernières versions, sur ordinateur et sur mobile (décision de l'équipe) | Tests Playwright avec Chromium |
| Observabilité | `/health` et `/metrics` sur chaque service, journaux JSON centralisés 30 jours, alerte en moins de 2 min | Supervision SRC |
| Sauvegarde | Base sauvegardée chaque nuit, restauration démontrée | Démonstration de restauration (SRC) |
| Information | Mention « Plateforme de démonstration — projet étudiant — aucun argent réel » sur chaque page, nom et logo inventés | Recette |

«complet» Cibles de production : ordre en moins de 300 ms, prix poussé en moins de 100 ms, 10 000 utilisateurs connectés, disponibilité de 99,9 %, aucun ordre perdu, RGPD complet, DORA, hébergement dans l'UE, journaux inaltérables 5 ans.

### 2.3 Contraintes

| Type | Contrainte | Conséquence pour la conception |
| --- | --- | --- |
| Technique imposée | MetaTrader 5 exécute les ordres et tient les soldes ; son API Manager est une bibliothèque Windows (C++) | Pont MT5 en Rust sur une VM Windows, derrière l'interface `Mt5Gateway` ; l'API Manager est appelée par une fine couche C++ exposée à Rust |
| Technique imposée | Pile du cahier des charges : React, NestJS, PostgreSQL + TimescaleDB, Redis, Keycloak, Docker | Section 4.8 |
| Hébergement | Hyperviseur Hyper-V de l'école, administré par l'équipe SRC ; pare-feu qui refuse tout par défaut | Chaque port et chaque flux sont listés et livrés à l'équipe SRC |
| Dépendance | Accès MT5 (licence, identifiants API Manager) fournis par l'équipe SRC | Développement sur MetaApi et sur un faux MT5 en attendant |
| Délais | Planning commun en 4 phases (cadrage, fondations, fonctionnalités, recette et soutenance) ; dates à fixer avec l'équipe SRC | Priorités P1/P2/P3, sprints DEV suivis dans Jira |
| Budget | Aucun budget prévu par les cahiers des charges | Outils gratuits ou open source ; MetaApi gratuit (2 comptes démo) |
| Organisation | Deux équipes (5 DEV, 4 SRC), un Jira commun | Livrables d'interface : ports, flux, `docker-compose.yml`, `.env.example` |
| Réglementaire | V1 sans argent réel, sans agrément, sans KYC | Mention démo sur chaque page ; le «complet» est prévu dans le modèle mais pas développé |

---

## 3. Conception fonctionnelle

### 3.1 Acteurs et cas d'utilisation

Le [diagramme de cas d'utilisation général](diagrammes/01-cas-utilisation-general.md) présente tous les cas de la plateforme.

| Acteur | Rôle |
| --- | --- |
| Visiteur | Consulte l'accueil et s'inscrit |
| Trader | Utilisateur connecté : comptes démo, ordres, analyse, copies, bots |
| Fournisseur | Trader qui publie un compte pour être copié (rôle `provider`) |
| Administrateur | Back-office : utilisateurs, symboles, suspensions, audit (rôle `admin`) |
| «complet» Conformité | Valide le KYC et les retraits |
| Systèmes | Keycloak, serveur MT5, service e-mail, source de prix ; «complet» prestataires KYC et paiement |

### 3.2 Cas d'utilisation détaillés

Six fiches décrivent les cas principaux, au même format : acteurs, préconditions, **scénario** nominal (tableau N° / Acteur / Action), **écarts** (scénarios alternatifs, numérotés d'après l'étape où ils surviennent), postconditions et **règles** métier reliées aux exigences. Les diagrammes de ces cas restent disponibles (fichiers [02 à 06](README.md#diagrammes-uml-mermaid)).

| Fiche | Rédaction | État |
| --- | --- | --- |
| 3.2.1 S'inscrire | Esther Kodo | Relue, corrigée et validée |
| 3.2.2 Se connecter (TOTP) | Sulayman Canteau, Esther Kodo | Relue et validée par Esther Kodo |
| 3.2.3 Analyser l'état de ses comptes | Primaël Adjovi | Relue, corrigée et validée |
| 3.2.4 Passer et gérer des ordres | Sulayman Canteau, Primaël Adjovi | Relue et validée par Primaël Adjovi |
| 3.2.5 Publier son profil de fournisseur | Esther Kodo | Relue, corrigée et validée |
| 3.2.6 Suspendre un compte, une copie ou un bot | Esther Kodo | Relue, corrigée et validée |

#### 3.2.1 S'inscrire

*Rédigé par Esther Kodo, relu et validé.* Séquence : [S1](diagrammes/13-sequence-s1-inscription.md).

**Acteurs** — principal : Visiteur ; secondaires : Keycloak (gestion des identités), Service e-mail (systèmes).

**Préconditions**

- Le visiteur n'est pas encore inscrit sur la plateforme.
- La plateforme est accessible.
- Le service Keycloak est disponible.

**Scénario nominal**

| N° | Acteur | Action |
| --- | --- | --- |
| 1 | Visiteur | Clique sur « Créer un compte ». |
| 2 | Système | Redirige le visiteur vers la page d'inscription de Keycloak. |
| 3 | Keycloak | Affiche le formulaire d'inscription. |
| 4 | Visiteur | Saisit son adresse e-mail et son mot de passe. |
| 5 | Visiteur | Valide le formulaire. |
| 6 | Keycloak | Vérifie la politique de mot de passe et crée le compte utilisateur. |
| 7 | Keycloak | Envoie un e-mail de confirmation au visiteur par le service e-mail. |
| 8 | Visiteur | Ouvre l'e-mail reçu et clique sur le lien de confirmation. |
| 9 | Keycloak | Vérifie le lien et confirme l'adresse e-mail. |
| 10 | Système | Informe le visiteur que son inscription est confirmée et lui propose de se connecter. |

**Scénarios alternatifs (écarts)**

| Réf. | Situation | Comportement attendu |
| --- | --- | --- |
| 4a | Adresse e-mail ou mot de passe invalide | Keycloak affiche une erreur, avec la règle de mot de passe, et demande de corriger les informations. |
| 6a | Adresse e-mail déjà utilisée | Keycloak refuse la création du compte et signale le problème. |
| 7a | E-mail non reçu ou lien expiré | Le visiteur demande le renvoi de l'e-mail de confirmation (AUTH-05). |
| 9a | Lien de confirmation invalide | La confirmation échoue et le visiteur doit demander un nouveau lien. |

**Postconditions**

- Le compte utilisateur est créé dans Keycloak.
- L'adresse e-mail est confirmée.
- L'utilisateur peut poursuivre vers la connexion à la plateforme.
- L'utilisateur est créé dans la base de la plateforme à sa première connexion (`User.createFromToken`).

**Règles métier**

| Référence | Règle |
| --- | --- |
| RG1 – AUTH-01 | L'inscription nécessite une adresse e-mail et un mot de passe. |
| RG2 – AUTH-01 | L'adresse e-mail doit être confirmée. |
| RG3 – AUTH-01 | L'inscription est gérée par Keycloak. |
| RG4 – DEV-AUTH-01 | Aucun mot de passe ne transite par nos services. |
| RG5 – AUTH-01 | La politique de mot de passe est appliquée par Keycloak. |
| RG6 – RGPD | Seule l'adresse e-mail est collectée en V1. |

#### 3.2.2 Se connecter (TOTP)

*Rédigé par Sulayman Canteau, relu et validé par Esther Kodo.* Séquence : [S1](diagrammes/13-sequence-s1-inscription.md).

**Acteurs** — principal : Utilisateur inscrit (trader, fournisseur ou administrateur) ; secondaires : Keycloak, Service e-mail (systèmes).

**Préconditions**

- L'utilisateur est inscrit et son adresse e-mail est confirmée.
- Il possède une application d'authentification (TOTP) sur son téléphone.

**Scénario nominal**

| N° | Acteur | Action |
| --- | --- | --- |
| 1 | Utilisateur | Clique sur « Se connecter ». |
| 2 | Système | Redirige l'utilisateur vers Keycloak (OIDC Authorization Code + PKCE). |
| 3 | Utilisateur | Saisit son adresse e-mail et son mot de passe sur la page Keycloak. |
| 4 | Keycloak | À la première connexion, affiche un QR code à ajouter dans l'application d'authentification. |
| 5 | Utilisateur | Scanne le QR code et saisit le code TOTP affiché. |
| 6 | Keycloak | Vérifie le code et renvoie un code d'autorisation à la plateforme. |
| 7 | Système | Échange ce code contre un jeton d'accès et un jeton de rafraîchissement. |
| 8 | Système | À la première connexion, crée l'utilisateur dans sa base (`User.createFromToken`). |
| 9 | Système | Affiche « Mes comptes ». |

**Scénarios alternatifs (écarts)**

| Réf. | Situation | Comportement attendu |
| --- | --- | --- |
| 2a | Keycloak indisponible | La connexion est impossible ; un message invite à réessayer plus tard. |
| 3a | Adresse e-mail non confirmée | La connexion est refusée et le renvoi de l'e-mail de confirmation est proposé. |
| 3b | Mot de passe oublié | Keycloak envoie un e-mail de réinitialisation (AUTH-05). |
| 3c | 5 échecs consécutifs | Le compte est bloqué 15 minutes et un e-mail prévient l'utilisateur (AUTH-04). |
| 4a | Connexions suivantes | Pas de QR code : seul le code TOTP est demandé. |
| 5a | Code TOTP invalide | Keycloak affiche une erreur et redemande le code (les échecs comptent pour le blocage). |
| 6a | Connexion depuis un appareil inconnu | Un e-mail d'alerte « nouvel appareil » est envoyé (AUTH-04, NOT-01). |
| 9a | Compte suspendu par un administrateur | La connexion aboutit, mais le trading est désactivé et un bandeau explique la suspension. |
| 10 | L'utilisateur se déconnecte | La session de la plateforme et la session Keycloak sont fermées (AUTH-05). |

**Postconditions**

- L'utilisateur est connecté avec un jeton valide.
- Le TOTP est enrôlé.
- L'utilisateur existe dans la base de la plateforme.

**Règles métier**

| Référence | Règle |
| --- | --- |
| RG1 – AUTH-02 | Le TOTP est obligatoire : il est enrôlé à la première connexion puis demandé à chaque connexion. |
| RG2 – DEV-AUTH-01 | La plateforme utilise OIDC Authorization Code + PKCE ; aucun mot de passe ne transite par nos services. |
| RG3 – AUTH-04 | Blocage de 15 minutes après 5 échecs consécutifs. |
| RG4 – DEV-AUTH-02 | Les rôles `trader`, `provider` et `admin` viennent de Keycloak et sont vérifiés par la passerelle sur chaque route. |
| RG5 – Sécurité | Le jeton d'accès a une durée de vie courte ; il est renouvelé avec le jeton de rafraîchissement. |

#### 3.2.3 Analyser l'état de ses comptes

*Rédigé par Primaël Adjovi, relu et validé.*

**Acteurs** — principal : Trader ; secondaires : Serveur MT5, Keycloak (systèmes).

**Préconditions**

- Le trader est connecté et authentifié avec le TOTP.

**Scénario nominal**

| N° | Acteur | Action |
| --- | --- | --- |
| 1 | Trader | Demande l'analyse de ses comptes. |
| 2 | Système | Affiche la liste des comptes (ANA-01). |
| 3 | Trader | Choisit un compte. |
| 4 | Système | Affiche le tableau de bord en temps réel : solde, équité, marge, positions, P&L ouvert et réalisé (ANA-02). |
| 5 | Système | Affiche les statistiques de performance : courbe d'équité, rendement, taux de réussite, gains et pertes moyens, profit factor, drawdown maximal, répartition par symbole (ANA-03). |
| 6 | Trader | Choisit la période (jour, semaine, mois) ; le système recalcule les statistiques pour cette période. |

**Scénarios alternatifs (écarts)**

| Réf. | Situation | Comportement attendu |
| --- | --- | --- |
| 2a | Aucun compte | Un message invite le trader à créer un compte démo ; fin du cas. |
| 4a | Serveur MT5 injoignable | Les dernières valeurs connues (instantané de la dernière minute) restent affichées avec un bandeau d'alerte ; l'API renvoie `MT5_UNAVAILABLE`. |
| 5a | Le compte n'a encore aucune position clôturée | Les statistiques sont vides et un message l'explique. |
| 5b | Option : historique des opérations | Le trader consulte l'historique paginé (CPT-03). |
| 5c | Option : comparaison | Le trader compare des comptes ou des périodes (ANA-04). |
| 5d | Option : export | Le trader exporte en CSV ou en PDF (ANA-04, CPT-03). |

**Postconditions**

- Le trader a consulté l'état de son compte.
- Aucune donnée de trading n'est modifiée.

**Règles métier**

| Référence | Règle |
| --- | --- |
| RG1 – AUTH-02 | L'accès est réservé à un trader connecté avec TOTP. |
| RG2 – ANA-02 | Le tableau de bord est mis à jour en temps réel. |
| RG3 – DEV-ANA-01 | Un instantané du compte est enregistré chaque minute. |
| RG4 – DEV-ANA-01 | Les statistiques sont recalculées à chaque clôture de position. |
| RG5 – DEV-REG-02 | Le relevé mensuel n'est disponible que pour un compte réel, en produit complet. |
| RG6 – ANA-05 | Les mêmes calculs servent aux profils fournisseurs et au suivi des bots. |
| RG7 – Sécurité | Un trader ne voit que ses propres comptes : l'appartenance est vérifiée sur chaque route `/accounts/{id}`. |
| RG8 – Accessibilité | Les gains et pertes sont signalés par un signe + ou −, pas seulement par la couleur. |

#### 3.2.4 Passer et gérer des ordres

*Rédigé par Sulayman Canteau, relu et validé par Primaël Adjovi.* Séquence : [S2](diagrammes/14-sequence-s2-ordre.md).

**Acteurs** — principal : Trader ; secondaires : Serveur MT5, Keycloak (systèmes).

**Préconditions**

- Le trader est connecté et authentifié avec le TOTP.
- Il possède au moins un compte démo, qui n'est pas suspendu.

**Scénario nominal**

| N° | Acteur | Action |
| --- | --- | --- |
| 1 | Trader | Ouvre le terminal de trading et choisit un compte et un symbole. |
| 2 | Système | Affiche le graphique et le prix en temps réel (PRX-03, TRD-06). |
| 3 | Trader | Remplit le ticket d'ordre : type (marché, limite ou stop), sens, volume, et éventuellement Stop Loss et Take Profit (TRD-01). |
| 4 | Trader | Valide l'ordre. |
| 5 | Système | Envoie l'ordre avec une clé d'idempotence ; la passerelle vérifie le jeton et la limite de débit. |
| 6 | Système | Vérifie que le compte appartient au trader et que la marge est suffisante, puis transmet l'ordre au pont MT5 (`TradingAccount.placeOrder`). |
| 7 | Serveur MT5 | Exécute l'ordre. |
| 8 | Système | Affiche la position et envoie la notification « ordre exécuté » (NOT-01). |
| 9 | Système | Recalcule à chaque tick la marge utilisée, la marge libre, le niveau de marge et le P&L, et les pousse à l'écran (TRD-03). |
| 10 | Trader | Modifie le Stop Loss ou le Take Profit, ou clôture la position, totalement ou partiellement (TRD-02). |

**Scénarios alternatifs (écarts)**

| Réf. | Situation | Comportement attendu |
| --- | --- | --- |
| 2a | Marché fermé | Le prix est figé, un bandeau « marché fermé » s'affiche et les boutons d'ordre sont désactivés (PRX-08). |
| 3a | Ordre avec trailing stop | Le trader ajoute un trailing stop (TRD-01, P3). |
| 3b | Ticket incomplet ou volume invalide | Le système signale le champ en erreur et bloque l'envoi. |
| 5a | Plus de 10 ordres par seconde sur le compte | La passerelle refuse l'ordre (429). |
| 5b | Double clic ou requête rejouée | La même clé d'idempotence renvoie le résultat déjà enregistré : aucune seconde position (DEV-TRD-02). |
| 6a | Marge insuffisante | L'ordre est refusé avec le code `INSUFFICIENT_MARGIN` (422). |
| 6b | Pont MT5 ou serveur MT5 indisponible | L'ordre n'est pas envoyé ; l'API renvoie `MT5_UNAVAILABLE`. |
| 6c | «complet» Contrôle de risque | L'ordre est refusé : limite d'exposition, compte bloqué ou levier dépassé (DEV-RSK-01). |
| 7a | MT5 refuse l'ordre | Le refus et son code sont affichés, et le trader est notifié (NOT-01). |
| 9a | Niveau de marge trop bas | MT5 déclenche l'appel de marge puis le stop-out ; la plateforme notifie le trader (TRD-04). |

**Postconditions**

- L'ordre est exécuté, en attente ou refusé, et son résultat est affiché.
- La position et le compte sont à jour à l'écran.
- L'opération est enregistrée dans l'historique.

**Règles métier**

| Référence | Règle |
| --- | --- |
| RG1 – DEV-TRD-01 | Toute exécution passe par le pont MT5 : aucun service n'écrit lui-même une position. |
| RG2 – DEV-TRD-02 | Chaque ordre porte une clé d'idempotence : un double clic ne crée pas deux positions. |
| RG3 – CPT-02 | Le levier dépend du groupe MT5 : 30:1 sur le forex majeur, 20:1 sur l'or. |
| RG4 – PRX-06 | XAUUSD est disponible pour tous les comptes démo, au même prix. |
| RG5 – Performance | Moins d'une seconde entre le clic et la confirmation, au 95e centile. |
| RG6 – API | Les refus suivent le format RFC 9457 avec un code métier. |
| RG7 – Sécurité | Un trader ne passe d'ordre que sur ses propres comptes. |

#### 3.2.5 Publier son profil de fournisseur

*Rédigé par Esther Kodo, relu et validé.*

**Acteurs** — principal : Fournisseur (trader qui souhaite partager sa stratégie) ; secondaires : Keycloak (système) ; Trader copieur (consulte le profil une fois publié).

**Préconditions**

- L'utilisateur est connecté et authentifié avec le TOTP.
- Il possède au moins un compte démo.
- Le service Keycloak est disponible.

**Scénario nominal**

| N° | Acteur | Action |
| --- | --- | --- |
| 1 | Fournisseur | Accède à la fonctionnalité de publication de profil. |
| 2 | Système | Affiche ses comptes démo. |
| 3 | Fournisseur | Sélectionne le compte démo qu'il souhaite publier. |
| 4 | Système | Vérifie que le compte appartient bien à l'utilisateur. |
| 5 | Fournisseur | Demande l'activation du rôle fournisseur. |
| 6 | Système / Keycloak | Active le rôle fournisseur (`provider`) pour l'utilisateur. |
| 7 | Fournisseur | Rédige la description de sa stratégie de trading. |
| 8 | Système | Calcule les statistiques du compte avec les mêmes règles que l'analyse de compte. |
| 9 | Système | Prépare le profil public : performances, drawdown maximal, ancienneté et nombre de copieurs. |
| 10 | Fournisseur | Confirme la publication de son profil. |
| 11 | Système | Rend le profil visible dans le catalogue des fournisseurs (`ProviderProfile.publish`). |
| 12 | Système | Confirme au fournisseur que son profil a été publié. |

**Scénarios alternatifs (écarts)**

| Réf. | Situation | Comportement attendu |
| --- | --- | --- |
| 2a | Aucun compte démo disponible | Le système informe le fournisseur qu'il doit d'abord créer un compte démo. |
| 4a | Le compte sélectionné n'appartient pas à l'utilisateur | Le système refuse la sélection. |
| 6a | L'activation du rôle fournisseur échoue | Le système affiche un message d'erreur et ne poursuit pas la publication. |
| 7a | La description de la stratégie n'est pas renseignée | Le système demande au fournisseur de compléter la description. |
| 8a | Le compte n'a encore aucune position clôturée | Le système refuse la publication et explique qu'il faut au moins une position clôturée pour avoir des statistiques. |
| 9a | Le compte est piloté par un bot | Le profil porte un badge « bot » (BOT-05). |
| 9b | «complet» Compte réel | Le fournisseur définit son taux de commission (CPY-04). |
| 10a | Le fournisseur annule la publication | Le système abandonne l'opération et conserve le profil non publié. |
| 13 | Le fournisseur masque ou retire son profil | Le profil disparaît du catalogue (`ProviderProfile.withdraw`), toutes les copies en cours s'arrêtent et les copieurs sont notifiés (NOT-01). |

**Postconditions**

- Le rôle fournisseur est activé pour l'utilisateur.
- Le compte démo sélectionné est associé au profil fournisseur.
- Le profil public est créé et ses statistiques sont affichées.
- Le profil est visible dans le catalogue ; les autres traders peuvent le consulter et le copier.

**Règles métier**

| Référence | Règle |
| --- | --- |
| RG1 – CPY-01 | Un utilisateur peut activer le rôle fournisseur sur l'un de ses comptes. |
| RG2 – CPY-01 | Le profil public présente les performances, le drawdown maximal, l'ancienneté et le nombre de copieurs. |
| RG3 – ANA-05 | Les statistiques des profils utilisent les mêmes calculs que l'analyse de compte. |
| RG4 – DEV-AUTH-02 | Les rôles Keycloak sont `trader`, `provider` et `admin` ; ils sont vérifiés par la passerelle sur chaque route. |
| RG5 – AUTH-02 | Une connexion avec TOTP est obligatoire pour accéder aux fonctionnalités protégées. |
| RG6 – CPY-01 | Un compte a au plus un profil de fournisseur ; le fournisseur garde tous les droits du trader. |
| RG7 – CPY-06 | En V1 démo, la commission est calculée et affichée, mais jamais versée. |
| RG8 – CPY-05 | Seul le copieur arrête sa copie ; le fournisseur ne peut arrêter toutes ses copies qu'en retirant son profil. |
| RG9 – CPY-01 | Un profil n'est publié que si le compte a des statistiques (au moins une position clôturée) : le catalogue n'affiche jamais de profil vide. |

#### 3.2.6 Suspendre un compte, une copie ou un bot

*Rédigé par Esther Kodo, relu et validé.* Séquence : [S5](diagrammes/15-sequence-s5-suspension.md).

**Acteurs** — principal : Administrateur ; secondaires : «complet» Gestionnaire de risque ; Trader (concerné par la suspension) ; Keycloak, Serveur MT5 (systèmes).

**Préconditions**

- L'administrateur est authentifié avec le TOTP et possède le rôle `admin` dans Keycloak.
- Il se connecte depuis le réseau autorisé ; le back-office est accessible.
- L'élément à suspendre (utilisateur, copie ou bot) existe.

**Scénario nominal**

| N° | Acteur | Action |
| --- | --- | --- |
| 1 | Administrateur | Accède au back-office. |
| 2 | Système | Affiche les fonctionnalités d'administration. |
| 3 | Administrateur | Sélectionne la fonctionnalité « Suspendre ». |
| 4 | Système | Affiche les critères de recherche des utilisateurs, copies et bots. |
| 5 | Administrateur | Recherche et sélectionne l'élément à suspendre. |
| 6 | Système | Affiche la fiche de l'élément : comptes, opérations, journal d'audit. |
| 7 | Administrateur | Saisit le motif de la suspension. |
| 8 | Administrateur | Confirme la suspension. |
| 9 | Système | Exécute la suspension selon la cible : un utilisateur → chacun de ses comptes est suspendu, le trading est désactivé sur MT5, ses copies et ses bots passent à « Arrêtée par le système » ; une copie ou un bot → passe à « Arrêtée par le système ». |
| 10 | Système | Enregistre l'action dans le journal d'audit (`AuditLog.record`). |
| 11 | Système | Notifie le trader par e-mail et dans l'application (NOT-01). |
| 12 | Système | Confirme à l'administrateur que la suspension a été effectuée. |

**Scénarios alternatifs (écarts)**

| Réf. | Situation | Comportement attendu |
| --- | --- | --- |
| 5a | L'élément recherché n'existe pas | Le système indique qu'aucun résultat n'a été trouvé. |
| 5b | L'élément est déjà suspendu | Le système informe l'administrateur que l'élément est déjà suspendu. |
| 7a | Le motif n'est pas renseigné | Le système demande à l'administrateur de saisir un motif. |
| 8a | L'administrateur annule | Le système abandonne l'opération sans appliquer la suspension. |
| 8b | L'administrateur choisit aussi de clôturer les positions ouvertes | Les positions sont clôturées sur MT5 avant la suspension. |
| 8c | «complet» Compte réel | Un deuxième responsable valide la suspension avant qu'elle soit exécutée. |
| 9a | La suspension échoue | Le système affiche une erreur et conserve l'état précédent de l'élément. |
| 10a | L'enregistrement dans le journal d'audit échoue | La suspension est annulée : la suspension et sa trace sont enregistrées ensemble, ou pas du tout. |
| 13 | L'administrateur lève la suspension d'un utilisateur | Le trading est réactivé sur MT5 et la levée est tracée. Les copies et les bots arrêtés ne redémarrent pas seuls : le trader les relance. |

**Postconditions**

- L'utilisateur, la copie ou le bot concerné est suspendu et son état est mis à jour.
- L'action est enregistrée dans le journal d'audit.
- Le trader concerné est informé de la suspension.

**Règles métier**

| Référence | Règle |
| --- | --- |
| RG1 – DEV-BO-01 | Un administrateur peut suspendre un utilisateur, une copie ou un bot. |
| RG2 – DEV-BO-01 | Chaque action administrative est tracée dans le journal d'audit. |
| RG3 – DEV-AUTH-02 | Les routes `/admin/*` exigent le rôle `admin`, vérifié par la passerelle. |
| RG4 – AUTH-02 | Le TOTP est obligatoire à chaque connexion ; il est enrôlé à la première. |
| RG5 – NOT-01 | Les suspensions et les arrêts de copies ou de bots sont notifiés dans l'application et par e-mail. |
| RG6 – DEV-BO-01 | Le back-office n'est accessible que depuis le réseau autorisé. |
| RG7 – DEV-REG-02 | Le journal d'audit n'est jamais modifié ; il est conservé 30 jours en démo, 5 ans en produit complet. |
| RG8 – États | Une copie ou un bot suspendu passe à l'état « Arrêtée par le système ». |

### 3.3 Diagrammes de séquence

Les six scénarios de référence du cahier des charges sont décrits en Mermaid. **Chaque message envoyé à un objet est une méthode du [diagramme de classes](diagrammes/10-classes.md)** : les participants `utilisateur : User`, `compte : TradingAccount`, `copie : CopySubscription`… sont des instances de ces classes, et `«interface» Mt5Gateway` est le pont MT5.

| Scénario | Diagramme | Méthodes du diagramme de classes utilisées |
| --- | --- | --- |
| S1 — Inscription et première connexion avec TOTP | [13-sequence-s1-inscription.md](diagrammes/13-sequence-s1-inscription.md) | `User.createFromToken`, `User.openAccount`, `Mt5Gateway.createAccount` |
| S2 — Passer un ordre et suivre la position | [14-sequence-s2-ordre.md](diagrammes/14-sequence-s2-ordre.md) | `TradingAccount.placeOrder`, `modifyPosition`, `closePosition` ; `RiskLimit.check` «complet» ; `Notification.send` ; `AccountStats.compute` ; `Mt5Gateway.sendOrder`, `modifyPosition`, `closePosition`, `readAccount` |
| S3 — Activer une copie et répliquer un ordre | [09-sequence.md, partie S3](diagrammes/09-sequence.md#s3--activer-une-copie-et-répliquer-un-ordre-du-fournisseur) | `CopySubscription.activate`, `replicate`, `stop`, `stopBySystem` ; `TradingAccount.placeOrder`, `closePosition` ; `Notification.send` ; `CopyMandate.isValid`, `RiskLimit.check` et `Commission.compute` «complet» ; `Mt5Gateway.sendOrder`, `closePosition` |
| S4 — Bot : signal, ordre et arrêt sur perte max | [09-sequence.md, partie S4](diagrammes/09-sequence.md#s4--bot--signal-ordre-et-arrêt-sur-perte-maximale) | `BotInstance.start`, `computeSignal`, `log`, `stop`, `stopBySystem` ; `TradingAccount.placeOrder` ; `Notification.send` ; `RiskLimit.check` «complet» ; `Mt5Gateway.sendOrder` |
| S5 — Suspension par un administrateur | [15-sequence-s5-suspension.md](diagrammes/15-sequence-s5-suspension.md) | `User.suspend`, `liftSuspension` ; `TradingAccount.suspend`, `liftSuspension`, `closePosition` ; `CopySubscription.stopBySystem` ; `BotInstance.stopBySystem` ; `AuditLog.record` ; `Notification.send` ; `Mt5Gateway.disableTrading`, `enableTrading`, `closePosition` |
| S6 — Dépôt et retrait «complet» | [16-sequence-s6-depot-retrait.md](diagrammes/16-sequence-s6-depot-retrait.md) | `TradingAccount.deposit`, `requestWithdrawal` ; `PaymentMethod.verify` ; `Transaction.confirm`, `approve` ; `AuditLog.record` ; `Mt5Gateway.credit`, `debit`, `readAccount` |

Méthodes du diagramme de classes qui n'interviennent dans aucun des six scénarios de référence, et le cas où elles servent :

| Méthode | Cas où elle sert |
| --- | --- |
| `TradingAccount.getStats` | Analyser l'état de ses comptes (3.2.3) |
| `TradingAccount.reset` | Réinitialiser un compte démo (CPT-01) |
| `User.delete` | Supprimer son compte (DEV-AUTH-03) |
| `ProviderProfile.publish`, `withdraw` | Publier ou retirer son profil de fournisseur (3.2.5) |
| `CopyMandate.revoke` | «complet» Révoquer le mandat actif avant d'en signer un nouveau ; l'historique des mandats est conservé (CPY-07) |

### 3.4 Activités et cycle de vie d'une copie ou d'un bot

Le [diagramme d'activités](diagrammes/07-activites.md) décrit le déroulement commun d'une copie et d'un bot : choix du fournisseur ou du bot, réglages, vérifications, attente d'un déclencheur (ordre du fournisseur ou signal du bot), calcul du volume, contrôle de la perte maximale, envoi de l'ordre et enregistrement du résultat.

Le [diagramme d'états-transitions](diagrammes/08-etats-transitions.md) donne le cycle de vie d'une copie ou d'un bot. Ces états sont ceux de l'API (`RunStatus`) et de la base :

| État | Valeur API et base | Entrée dans l'état |
| --- | --- | --- |
| Configurée | `configured` | Création, ou relance après un arrêt par le système |
| «complet» Validation réglementaire | — | Activation sur un compte réel : mandat ou avertissement de risque |
| Active | `active` | Activation sur un compte démo |
| En redémarrage | `restarting` | Plantage d'un bot |
| Arrêtée par le système | `stopped_by_system` | Perte maximale atteinte, suspension par un administrateur, fournisseur retiré, ou 3 plantages en 10 minutes |
| Arrêtée | `stopped` | Arrêt par le trader, avec ou sans clôture des positions (état final) |

Il n'existe pas d'état « en pause » : pour reprendre, le trader relance une copie ou un bot arrêté par le système.

### 3.5 Écrans et maquettes

L'application compte 12 écrans, responsive de 360 à 1440 px, en thème sombre. Chaque page affiche la mention « démonstration ».

| Écran | Contenu | Priorité |
| --- | --- | --- |
| Accueil public | Présentation, prix en direct, inscription | P2 |
| Connexion / inscription | Pages Keycloak aux couleurs de la plateforme, enrôlement TOTP | P1 |
| Mes comptes | Une carte par compte : solde, équité, P&L du jour, badges copie et bot ; créer, réinitialiser | P1 |
| Terminal de trading | Graphique, liste des symboles, ticket d'ordre, positions et ordres en attente | P1 |
| Analyse du compte | Courbe d'équité, indicateurs, répartition par symbole, historique | P1 |
| Catalogue des fournisseurs | Liste filtrable : rendement, drawdown, ancienneté, copieurs | P1 |
| Profil d'un fournisseur | Statistiques, courbe, positions récentes, bouton « Copier » | P1 |
| Mes copies | Copies actives, paramètres, réplications et refus, arrêt | P1 |
| Catalogue des bots | Fiche par bot : stratégie, paramètres, risques | P1 |
| Mes bots | Instances, statut, résultats, journal, démarrer et arrêter | P1 |
| Paramètres | Sécurité (TOTP, appareils), notifications, suppression du compte | P2 |
| Back-office | Utilisateurs, symboles, tableau de bord, audit | P2 |

«complet» Écrans ajoutés : vérification d'identité et questionnaire, dépôts et retraits, moyens de paiement, signature du mandat, relevés, commissions, back-office conformité.

Enchaînement des écrans :

```mermaid
flowchart LR
  ACC["Accueil public"] --> AUTH["Connexion / inscription<br/>Keycloak + TOTP"]
  AUTH --> CPT["Mes comptes"]
  CPT --> TERM["Terminal de trading"]
  CPT --> ANA["Analyse du compte"]
  TERM --> ANA
  CPT --> CAT["Catalogue des fournisseurs"]
  CAT --> PROF["Profil d'un fournisseur"]
  PROF -->|Copier| COP["Mes copies"]
  CPT --> CBOT["Catalogue des bots"]
  CBOT -->|Activer| MBOT["Mes bots"]
  CPT --> PAR["Paramètres"]
  AUTH -->|rôle admin| BO["Back-office"]

  classDef v1 fill:#7FD0F5,stroke:#000,color:#000
  class ACC,AUTH,CPT,TERM,ANA,CAT,PROF,COP,CBOT,MBOT,PAR,BO v1
```

Un menu permanent donne accès à Mes comptes, Terminal, Fournisseurs, Bots, Notifications et Paramètres depuis tous les écrans connectés.

**Maquettes des 5 écrans clés de la V1.** Elles sont réalisées sur Figma ([fichier Figma](https://www.figma.com/design/Ct1kY8jBIe6XzHIAOYgca2)), avec une bibliothèque de composants locaux réutilisée par tous les écrans : bouton, étiquette, onglet de menu, en-tête, bandeau de démonstration, indicateur, carte de compte, carte de bot. Ces composants préfigurent les composants React. Les exports en image sont dans le dossier [maquettes/](maquettes/). Les chiffres affichés sont des données d'exemple.

| Écran | Exigences | Maquette |
| --- | --- | --- |
| Mes comptes | CPT-01 à 03 | [01-mes-comptes.png](maquettes/01-mes-comptes.png) |
| Terminal de trading | TRD-01 à 04, TRD-06, PRX-03 | [02-terminal-de-trading.png](maquettes/02-terminal-de-trading.png) |
| Analyse du compte | ANA-01 à 05, CPT-03 | [03-analyse-du-compte.png](maquettes/03-analyse-du-compte.png) |
| Fournisseurs et copie | CPY-01 à 03, CPY-05, CPY-06 | [04-fournisseurs-et-copie.png](maquettes/04-fournisseurs-et-copie.png) |
| Mes bots | BOT-01 à 05 | [05-mes-bots.png](maquettes/05-mes-bots.png) |

![Mes comptes](maquettes/01-mes-comptes.png)

![Terminal de trading](maquettes/02-terminal-de-trading.png)

![Analyse du compte](maquettes/03-analyse-du-compte.png)

![Fournisseurs et copie](maquettes/04-fournisseurs-et-copie.png)

![Mes bots](maquettes/05-mes-bots.png)

Les 7 autres écrans (accueil public, connexion, catalogue des bots, profil d'un fournisseur en page seule, paramètres, back-office, notifications) reprennent ces composants ; ils seront dessinés au fil des sprints.

---

## 4. Conception technique

### 4.1 Architecture applicative

**Style retenu : microservices légers derrière une passerelle API**, avec des échanges synchrones (HTTP) et asynchrones (événements Redis Streams), et un **pont MT5 en adaptateur** (patron ports et adaptateurs).

L'application se découpe en **5 services métier derrière une passerelle unique**. **Seul le pont MT5 parle au serveur MetaTrader 5**, qui exécute les ordres et tient les soldes. Le copy trading et les bots n'exécutent rien eux-mêmes : ils passent des ordres par le pont, avec les mêmes contrôles qu'un client.

| Couche | Contenu |
| --- | --- |
| Présentation | Application web React (SPA) ; TanStack Query garde en cache les réponses de l'API, le WebSocket met à jour l'écran |
| Passerelle | trading-gateway : authentification, rôles, limitation de débit, routage, WebSocket |
| Métier | 5 services NestJS ; dans chacun, modules en couches : contrôleur (HTTP) → service (règles métier) → dépôt (accès aux données) |
| Intégration | Pont MT5 : l'interface `Mt5Gateway` isole le métier de MT5 ; on change d'implémentation sans toucher aux services |
| Données | PostgreSQL + TimescaleDB (données et séries), Redis (cache, pub/sub, événements, verrous) |

```mermaid
flowchart LR
  WEB["Application web<br/>React + Vite + TS"]
  BO["Back-office<br/>rôle admin"]
  KC["Keycloak<br/>OIDC + TOTP"]
  GWY["trading-gateway<br/>passerelle NestJS"]

  subgraph SVC["Services métier NestJS"]
    TR["svc-trading<br/>comptes, ordres, positions"]
    AN["svc-analyse<br/>instantanés, statistiques"]
    CP["svc-copy<br/>réplication des ordres"]
    BT["svc-bots<br/>exécution des bots"]
    NO["svc-notifications<br/>e-mail, in-app"]
  end

  BR["mt5-gateway<br/>interface Mt5Gateway"]
  MT5["Serveur MT5"]
  PG[("PostgreSQL 16<br/>+ TimescaleDB")]
  RD[("Redis 7<br/>cache, pub/sub, Streams")]
  CPAY["«complet» Service<br/>Conformité et paiements"]

  WEB -->|HTTPS REST /api/v1, WSS /ws/v1| GWY
  BO -->|HTTPS /api/v1/admin| GWY
  WEB -->|OIDC + PKCE| KC
  GWY -.->|vérification du jeton| KC
  GWY --> TR
  GWY --> AN
  GWY --> CP
  GWY --> BT
  GWY --> NO
  GWY -.-> CPAY
  TR -->|ordres, comptes| BR
  CP -->|ordres copiés| BR
  BT -->|ordres du bot| BR
  BR -->|API Manager| MT5
  BR -.->|deal.opened, prix| RD
  RD -.-> CP
  RD -.-> BT
  RD -.-> NO
  SVC --> PG
  SVC --> RD

  classDef v1 fill:#7FD0F5,stroke:#000,color:#000
  classDef complet fill:#FFFFFF,stroke:#000,stroke-dasharray:5 5,color:#000
  class WEB,BO,KC,GWY,TR,AN,CP,BT,NO,BR,MT5,PG,RD v1
  class CPAY complet
```

Principes retenus :

- **Point d'entrée unique** : toute l'API publique passe par la passerelle sous `/api/v1`. Le pont MT5 n'est jamais exposé.
- **MT5 source de vérité** pour les soldes, positions et transactions ; notre base garde le reste et une copie de l'historique pour l'analyse.
- **Services sans état**, en 2 instances minimum : l'état vit dans PostgreSQL et Redis, jamais en mémoire d'un service.
- **Événements entre services** par Redis Streams (`deal.opened`, prix, suspensions), Kafka seulement si la charge l'exige plus tard.
- **Un seul langage métier (TypeScript)** ; Rust uniquement dans le pont MT5, pour un service rapide, sûr en mémoire et qui tourne sur la VM Windows à côté du serveur MT5.

### 4.2 Schéma C4 : contexte et conteneurs

Niveau 1, **contexte** : la plateforme, ses utilisateurs et les systèmes avec lesquels elle échange.

```mermaid
flowchart TB
  TRADER["👤 Trader / Fournisseur<br/>navigateur web"]
  ADMIN["👤 Administrateur<br/>back-office"]
  PLAT["Plateforme de trading<br/>«système étudié»"]
  MT5["⚙️ Serveur MetaTrader 5<br/>géré par l'équipe SRC"]
  PRIX["⚙️ Source de prix XAUUSD"]
  MAIL["⚙️ Service d'envoi d'e-mails"]
  KYC["⚙️ «complet» Prestataires KYC et paiement"]

  TRADER -->|HTTPS, WSS| PLAT
  ADMIN -->|HTTPS, réseau autorisé| PLAT
  PLAT -->|API Manager : comptes, ordres| MT5
  PRIX -->|cotations| MT5
  PLAT -->|SMTP| MAIL
  PLAT -.->|API, webhooks| KYC

  classDef v1 fill:#7FD0F5,stroke:#000,color:#000
  classDef ext fill:#FFFFFF,stroke:#000,color:#000
  classDef complet fill:#FFFFFF,stroke:#000,stroke-dasharray:5 5,color:#000
  class PLAT v1
  class TRADER,ADMIN,MT5,PRIX,MAIL ext
  class KYC complet
```

Niveau 2, **conteneurs** : c'est le diagramme de la section 4.1 (application web, passerelle, 5 services, pont MT5, Keycloak, PostgreSQL, Redis). Le niveau 3, **composants**, correspond aux modules de chaque service (section 4.3) et au [diagramme de classes](diagrammes/10-classes.md).

### 4.3 Composants applicatifs

| Composant | Technologie | Port | Responsabilité | Exigences principales |
| --- | --- | --- | --- | --- |
| Application web | React, Vite, TypeScript, TanStack Query, Lightweight Charts | — (servie par Nginx) | 12 écrans, responsive 360 à 1440 px, thème sombre, mention « démonstration » | PRX-03, TRD-06, ANA-01 |
| trading-gateway | NestJS | 3000 | Validation du jeton, rôles, limitation de débit, routage, WebSocket `/ws/v1`, OpenAPI 3.1 | DEV-AUTH-02 |
| svc-trading | NestJS | 3001 | Utilisateurs, comptes démo, ordres, positions, historique | CPT-01 à 03, TRD-01 à 04 |
| svc-analyse | NestJS | 3002 | Instantanés chaque minute, statistiques, courbe d'équité | ANA-01 à 05, DEV-ANA-01 |
| svc-copy | NestJS | 3003 | Profils fournisseurs, abonnements, moteur de réplication | CPY-01 à 06, DEV-CPY-01/02 |
| svc-bots | NestJS | 3004 | Catalogue, instances, signaux, journal, redémarrage | BOT-01 à 05, DEV-BOT-01 |
| svc-notifications | NestJS | 3005 | Notifications in-app (WebSocket) et e-mail | NOT-01, NOT-02 |
| mt5-gateway | Rust (Tokio, Axum) | 5000 | Implémente `Mt5Gateway` sur l'API Manager (via une couche C++) ; seul composant qui parle à MT5 | DEV-TRD-01, BOT-03 |
| Keycloak | Keycloak (conteneur) | 8080 | Inscription, connexion OIDC + PKCE, TOTP, rôles `trader`, `provider`, `admin` | AUTH-01 à 05, DEV-AUTH-01 |
| «complet» Service Conformité et paiements | NestJS | à définir | KYC, questionnaire d'adéquation, dépôts et retraits, webhooks des prestataires | KYC-01 à 03, CPT-04, DEV-PAY-01/02 |

Les ports 3001 à 3005 suivent l'ordre des services ci-dessus : c'est une proposition à confirmer avec l'équipe SRC (voir les [points ouverts](#82-points-ouverts)).

**Le pont MT5.** `Mt5Gateway` est une interface (voir le [diagramme de classes](diagrammes/10-classes.md)) avec trois implémentations, choisies par configuration :

| Implémentation | Usage |
| --- | --- |
| `FakeMt5Gateway` | Tests unitaires et d'intégration, en mémoire |
| `MetaApiGateway` | Développement, en attendant le serveur MT5 (2 comptes démo gratuits) |
| `ManagerApiGateway` | Recette, démo et production, sur le serveur MT5 de l'équipe SRC |

**Organisation du code** (monorepo) : `apps/web`, `apps/gateway`, `services/*`, `bridge-mt5` (code du service `mt5-gateway`), `packages/shared` (types partagés, dont la liste des événements).

### 4.4 Communications entre composants

| De → vers | Protocole | Contenu |
| --- | --- | --- |
| Navigateur → passerelle | HTTPS, REST `/api/v1` | Requêtes de l'utilisateur, jeton Bearer |
| Navigateur ↔ passerelle | WSS `/ws/v1`, authentifié par le premier message (jamais de jeton dans l'URL) | Canaux `prices:{symbole}`, `account:{id}`, `positions:{id}`, `copy:{subscriptionId}`, `bot:{instanceId}`, `notifications` ; ping toutes les 20 s |
| Navigateur ↔ Keycloak | OIDC Authorization Code + PKCE | Connexion, TOTP, jetons |
| Passerelle → services | HTTP interne | Requêtes validées et routées |
| Services → pont MT5 | HTTP interne (port 5000) | Création de compte, ordres, lecture d'état |
| Pont MT5 → Redis Streams → services | Redis Streams | `deal.opened` et suivants, prix, événements de suspension |
| Services → PostgreSQL / Redis | Protocoles natifs | Données, cache, verrous |

Le contrat détaillé de l'API (routes, paramètres, schémas, codes de réponse) est le fichier [api/openapi.yaml](api/openapi.yaml) (OpenAPI 3.1, version 1.1.1). **Il fait foi pour les noms de routes** : il précise le tableau de routes du cahier des charges. Le résumé est en [4.5](#45-api-rest-et-temps-réel).

Règles d'échange communes :

- **Erreurs** au format RFC 9457 (`application/problem+json`) avec un code métier : `INSUFFICIENT_MARGIN`, `MARKET_CLOSED`, `MT5_UNAVAILABLE`…
- **Idempotence** : chaque ordre porte l'en-tête `Idempotency-Key` ; une même clé renvoie le résultat déjà enregistré sans créer de seconde position (DEV-TRD-02).
- **Pagination** par curseur (`?cursor=&limit=`, 100 au maximum) ; la réponse renvoie `nextCursor`, `null` à la dernière page.
- **Montants** en chaînes décimales (`"1250.50"`) pour éviter les erreurs d'arrondi ; dates en ISO 8601, en UTC.
- **Authentification du WebSocket** : le navigateur ne peut pas ajouter d'en-tête à une connexion WebSocket, et un jeton placé dans l'URL finirait dans les journaux de Nginx. Le client ouvre donc `wss://<domaine>/ws/v1` sans jeton ; un utilisateur connecté envoie aussitôt le message `{"op":"auth","token":"<jeton d'accès>"}` comme premier message. Sans authentification, seuls les canaux publics `prices:*` sont autorisés, et toute demande d'abonnement à un canal privé (`account`, `positions`, `copy`, `bot`, `notifications`) est refusée. Avant l'expiration du jeton, le client renvoie un message `auth` avec le jeton renouvelé par Keycloak ; si le jeton expire sans renouvellement, la passerelle ferme la connexion avec le code `4401` et le client se reconnecte.
- **Deux instances par service** : les messages WebSocket passent par Redis pub/sub pour atteindre le bon client, et une tâche qui ne doit tourner qu'une fois (instantané, bot, réplication) prend un verrou Redis.
- **Limite de débit partagée** : les compteurs de la limite de débit (10 ordres par seconde et par compte, 100 requêtes par minute et par IP) sont tenus dans Redis, pas dans la mémoire de la passerelle. Les 2 instances voient donc la même limite : sans compteur partagé, chacune compterait de son côté et la limite réelle doublerait.

Parcours d'un ordre copié (S3) : le fournisseur ouvre une position → MT5 la notifie au pont → le pont publie `deal.opened` dans Redis Streams → svc-copy calcule le volume de chaque copieur → il envoie un ordre par copieur au pont, avec une clé d'idempotence → le résultat est écrit dans `copy_executions` et poussé au copieur par WebSocket.

### 4.5 API REST et temps réel

Contrat réalisé par Paul Desplanques : [api/openapi.yaml](api/openapi.yaml), OpenAPI 3.1, version 1.1.1, lisible dans Swagger UI ou Redoc. Toutes les routes sont préfixées par `/api/v1` et passent par trading-gateway. Chaque requête porte le jeton Keycloak ; les routes `/admin` exigent le rôle `admin`.

| Groupe | Routes principales | Service | Exigences |
| --- | --- | --- | --- |
| Profil | `GET` et `DELETE /me`, `GET /me/devices` | trading-gateway, Keycloak | AUTH-03, AUTH-05 |
| Comptes | `/accounts`, `/accounts/{accountId}`, `.../reset`, `.../export` | svc-trading | CPT-01 à CPT-03 |
| Trading | `/accounts/{accountId}/orders`, `.../positions`, `.../positions/{positionId}/close`, `.../deals` | svc-trading | TRD-01 à TRD-04 |
| Prix | `/symbols`, `/symbols/{symbol}/quote`, `/symbols/{symbol}/candles` (M1 à MN) | svc-trading | TRD-06, PRX-03 à PRX-08 |
| Copy trading | `/providers`, `/me/provider-profile`, `/copy-subscriptions` | svc-copy | CPY-01 à CPY-07 |
| Analyse | `/accounts/{accountId}/analytics`, `.../analytics/equity-curve` | svc-analyse | ANA-01 à ANA-05 |
| Bots | `/bots`, `/bot-instances`, `.../start`, `.../stop`, `.../logs` | svc-bots | BOT-01 à BOT-06 |
| Notifications | `/notifications`, `.../read`, `/notification-preferences` | svc-notifications | NOT-01, NOT-02 |
| Back-office | `/admin/dashboard`, `/admin/users`, `PUT` et `DELETE` sur `.../suspension` (utilisateur, copie, bot), `/admin/symbols/{symbol}`, `/admin/audit-logs` | trading-gateway, services concernés | DEV-BO-01 |
| Exploitation | `/health`, `/metrics` | chaque service | Supervision (section 5.4) |

Points du contrat repris par les séquences :

- **États d'une copie ou d'un bot** (`RunStatus`) : `configured`, `active`, `restarting`, `stopped_by_system`, `stopped`, comme le diagramme d'états-transitions. Il n'y a pas d'état « en pause ».
- **Création d'un compte démo** : solde initial fixe de 10 000 € et levier du groupe MT5 ; le client ne choisit ni l'un ni l'autre.
- **Ordres** : un seul point d'entrée, `POST .../orders`, dont le corps varie selon le type (`market`, `limit`, `stop`) ; un refus renvoie son code métier dans `rejectCode`.
- **Erreurs** : `application/problem+json` avec le champ `code` (section 4.4). Depuis la version 1.1.1, les routes renvoient aussi `429` (limite de débit dépassée) et `502` quand le serveur MT5 est injoignable (code `MT5_UNAVAILABLE`).
- **Temps réel** : OpenAPI ne décrit pas les WebSocket ; le canal `wss://<domaine>/ws/v1` est documenté dans le fichier sous `GET /ws/v1` (authentification par le premier message `auth`, abonnement aux canaux, messages JSON : voir la section 4.4).
- **Serveurs** : développement sur `http://localhost:3000/api/v1` ; les domaines de recette et de démo restent à fixer par l'équipe SRC.

Toute modification du contrat passe par une pull request sur `api/openapi.yaml`, et la CI vérifie le schéma (section 7.1).

### 4.6 Modèle objet

Le [diagramme de classes](diagrammes/10-classes.md) décrit le modèle métier : `User`, `TradingAccount`, `ProviderProfile`, `CopySubscription`, `BotInstance`, `Notification`, `AuditLog`… avec leurs attributs et leurs **méthodes**, que les diagrammes de séquence appellent (section 3.3). L'interface `Mt5Gateway` et ses trois implémentations (`FakeMt5Gateway`, `MetaApiGateway`, `ManagerApiGateway`) y sont représentées par une relation de réalisation.

**Nommage** : classes, attributs et méthodes sont en anglais, comme l'OpenAPI et le code ; les attributs reprennent les noms de l'OpenAPI quand ils existent. Le diagramme fixe aussi quatre règles : `stop(closePositions)` pour un arrêt par le trader et `stopBySystem(reason)` pour tout arrêt automatique, sur les copies comme sur les bots ; `modifyPosition` renvoie un `OrderResult` ; une copie garde l'historique de ses mandats, avec un seul mandat actif ; un retrait au-delà du seuil est validé par deux responsables différents (`Transaction.approve`, appelée deux fois).

### 4.7 Modèle de données

PostgreSQL 16 stocke les utilisateurs, comptes, copies, bots, statistiques et une copie de l'historique. MT5 reste la source de vérité pour les soldes et les positions. Les tables « série » (`account_snapshots`, `price_bars`) sont des hypertables TimescaleDB, avec des agrégats continus de M1 à MN pour les bougies (PRX-04). Le modèle compte 21 tables : 14 en V1, 7 ajoutées par migration pour le produit complet, sans modifier celles de la V1.

| Livrable | Contenu |
| --- | --- |
| [MCD (Merise)](diagrammes/17-mcd.md) | Entités, propriétés, associations et cardinalités Merise |
| [MLD](diagrammes/11-mld.md) | Tables, clés primaires et étrangères |
| [Dictionnaire de données](annexes/dictionnaire-de-donnees.md) | Chaque colonne : type, contraintes, description |
| [Script SQL](annexes/schema.sql) | Création des 21 tables sur PostgreSQL 16, testée ; référence pour écrire les migrations TypeORM |

Règles de données :

- Montants en `NUMERIC` (jamais de nombre à virgule flottante), dates en `TIMESTAMPTZ` en UTC.
- Migrations TypeORM versionnées dans le dépôt, appliquées automatiquement au déploiement ; une entité TypeORM par table, nommée comme la classe du diagramme.
- `audit_log` : ajout seul, un trigger refuse toute modification ; conservé 30 jours en démo, 5 ans en produit complet (DEV-REG-02).
- Identifiants MT5 : seul le login est stocké ; les mots de passe trader et investisseur sont affichés une seule fois (DEV-CPT-01).
- Idempotence en base : une réplication est unique par copie et par ticket source (`copy_executions`) ; les ordres, réplications et journaux de bot portent leur `idempotency_key`.
- Nommage : tables et colonnes en anglais et en `snake_case`, comme l'OpenAPI ; les mots réservés SQL sont évités (`mt5_group`, `order_data`).
- «complet» Un seul mandat de copie actif à la fois (index unique partiel sur `copy_mandates`) ; deux responsables différents pour valider un retrait (`transactions.first_approver_id` et `second_approver_id`) ; une commission versée est reliée à sa transaction (`commissions.transaction_id`).

### 4.8 Choix technologiques

| Besoin | Choix | Pourquoi | Alternatives écartées |
| --- | --- | --- | --- |
| Interface web | React + Vite + TypeScript | Écosystème le plus large, typage partagé avec le back, build rapide | Angular (plus lourd à prendre en main), Vue (moins utilisé par l'équipe) |
| Données côté client | TanStack Query | Cache et resynchronisation des données serveur sans code maison | Redux (beaucoup de code pour le même résultat) |
| Graphiques de prix | Lightweight Charts | Gratuit, conçu pour les bougies financières, léger | Chart.js (pas fait pour la finance), widget TradingView (pas maîtrisable) |
| Services | NestJS (Node.js, TypeScript) | Structure en modules, injection de dépendances, OpenAPI et WebSocket intégrés, même langage que le front | Express seul (pas de structure), Spring Boot (second langage pour toute l'équipe) |
| Pont MT5 | Rust (Tokio pour l'asynchrone, Axum pour l'API HTTP interne) ; API Manager appelée par FFI à travers une fine couche C++ | Décision de l'équipe : performances proches du C++, sûreté mémoire sans ramasse-miettes (pas de pause pendant l'envoi d'un ordre), un seul binaire à déployer sur la VM Windows | C# / .NET 8 (version .NET de l'API Manager plus simple à appeler, mais second environnement d'exécution) |
| Base de données | PostgreSQL 16 + TimescaleDB | Relationnel et transactionnel pour le registre, séries temporelles dans la même base | MongoDB (pas de transactions fortes entre documents), InfluxDB (deuxième base à gérer) |
| Cache et événements | Redis 7 (cache, pub/sub, Streams) | Un seul outil pour le cache, la diffusion WebSocket entre instances et les événements | RabbitMQ ou Kafka (un outil de plus, surdimensionné pour la V1) |
| Identité | Keycloak | OIDC, PKCE, TOTP et rôles standard ; aucun mot de passe chez nous | Authentification maison (risquée), Auth0 (payant, données hors de l'école) |
| Conteneurs | Docker + Docker Compose | Même environnement du poste au serveur, simple à livrer à l'équipe SRC | Kubernetes (gardé pour le produit complet) |
| Intégration continue | GitHub Actions | Le code est sur GitHub, gratuit pour le projet | GitLab CI (autre plateforme) |
| Tests | Vitest, `cargo test`, Testcontainers, Playwright, k6 | Rapides, gratuits, couvrent unitaire, intégration, bout en bout et charge | Jest (plus lent), Cypress (moins adapté aux tests de charge et au WebSocket), JMeter (plus lourd) |
| Diagrammes | Mermaid dans le dépôt | Versionnés avec le code, relus en pull request, affichés par GitHub | Visual Paradigm ou draw.io (fichiers binaires difficiles à relire) |
| ORM | TypeORM | Intégration officielle à NestJS (`@nestjs/typeorm`), entités écrites en classes TypeScript proches du diagramme de classes, migrations versionnées | Prisma (schéma dans un langage à part, moins proche du modèle objet), Sequelize (typage TypeScript plus faible) |

### 4.9 Décisions d'architecture

| # | Décision | Pourquoi | Alternative écartée |
| --- | --- | --- | --- |
| D1 | Passerelle unique NestJS devant 5 services | Un seul point de contrôle du jeton, des rôles et du débit | Exposer chaque service |
| D2 | Pont MT5 derrière l'interface `Mt5Gateway` | Développer sans serveur MT5 (MetaApi, faux MT5), puis basculer sur l'API Manager sans toucher aux services | Appeler MT5 depuis chaque service |
| D3 | TypeScript partout, Rust seulement dans le pont MT5 | Un seul langage métier pour l'équipe ; un pont rapide et sûr en mémoire, au plus près de l'API Manager (bibliothèque Windows C++) | Pont en C# / .NET 8, tout en .NET |
| D4 | Keycloak pour l'identité | OIDC, PKCE et TOTP standard, aucun mot de passe chez nous | Authentification maison |
| D5 | PostgreSQL + TimescaleDB, MT5 source de vérité | Une seule base pour le registre et les séries temporelles | Base de séries temporelles séparée |
| D6 | Redis Streams pour les événements | Suffit pour la V1, déjà présent pour le cache | Kafka, gardé pour plus tard |
| D7 | Copy trading et bots en services maison | MT5 ne fournit pas le copy trading clé en main pour un broker | Expert Advisors dans des terminaux MT5 |
| D8 | Services sans état, 2 instances | Reprise en moins d'une minute | Une instance par service |

---

## 5. Infrastructure et déploiement

### 5.1 Diagramme de déploiement

Le diagramme complet est dans [12-deploiement.md](diagrammes/12-deploiement.md) (réalisé par Paul Desplanques). L'équipe SRC installe les nœuds ; l'équipe DEV livre les artefacts.

| Nœud (zone) | Environnement | Artefacts déployés | Ports |
| --- | --- | --- | --- |
| Poste client | Navigateur web | Application web React | — |
| Reverse proxy (DMZ) | VM Linux, Nginx, certificat TLS | Configuration Nginx, fichiers statiques du front | 80 (redirige), 443 (HTTPS, WSS) |
| Hôte applicatif (Applications) | VM Linux, Docker Compose | trading-gateway, 5 services, conteneur Keycloak | 3000, 3001 à 3005, 8080 — internes |
| Serveur MT5 (Applications) | VM Windows Server | Serveur MetaTrader 5 démo, mt5-gateway (Rust) | API Manager, 5000 — internes |
| Hôte données (Données) | VM Linux, Docker | PostgreSQL 16 + TimescaleDB, Redis 7 | 5432, 6379 — internes |
| Hôte supervision (Administration) | VM Linux, Docker | Prometheus, Grafana, Loki, sauvegarde | 9090, 3000, 3100 — VPN uniquement |

Systèmes externes : source de prix XAUUSD (sortie 443), service d'envoi d'e-mails (sortie 587), MetaApi en développement (sortie 443). «complet» Prestataires KYC et de paiement : API sortante en 443, webhooks entrants en 443 depuis leurs adresses IP.

### 5.2 Environnements

| Environnement | Où | Particularité |
| --- | --- | --- |
| Développement | Poste de chaque développeur, docker-compose local | MT5 remplacé par MetaApi ou par le faux MT5 |
| Recette | Infrastructure de l'équipe SRC | Déploiement automatique à chaque fusion sur `main` |
| Démo (V1) | Infrastructure de l'équipe SRC | Déploiement sur validation manuelle ; utilisé en soutenance |
| «complet» Production | Hébergeur dans l'UE, deux zones de disponibilité | Orchestrateur de conteneurs, MT5 démo et réel séparés, anti-DDoS et WAF, bases répliquées |

### 5.3 Pipeline CI/CD

Pipeline GitHub Actions, sur chaque pull request puis sur `main` : lint et formatage → tests unitaires et d'intégration → build des images Docker et scan Trivy → publication dans le registre (tag de version + SHA du commit) → déploiement automatique en recette → tests Playwright sur la recette. Le déploiement en démo se fait sur validation manuelle.

```mermaid
flowchart LR
  PR["Pull request"] --> LINT["Lint et formatage"]
  LINT --> TESTS["Tests unitaires<br/>et d'intégration"]
  TESTS --> BUILD["Build des images<br/>+ scan Trivy"]
  BUILD --> REG["Registre<br/>tag version + SHA"]
  REG -->|fusion sur main| REC["Déploiement<br/>en recette"]
  REC --> E2E["Tests Playwright<br/>sur la recette"]
  E2E -->|validation manuelle| DEMO["Déploiement<br/>en démo"]

  classDef v1 fill:#7FD0F5,stroke:#000,color:#000
  class PR,LINT,TESTS,BUILD,REG,REC,E2E,DEMO v1
```

Livraison à l'équipe SRC : un `docker-compose.yml` par environnement, un `.env.example`, la liste des ports et des flux de chaque service, l'export JSON du realm Keycloak, et une procédure de retour arrière (redéploiement du tag précédent).

### 5.4 Supervision, journaux et sauvegardes

Chaque service expose `/health` et `/metrics` (format Prometheus) et écrit des journaux JSON avec un identifiant de corrélation. L'équipe SRC fournit Prometheus, Grafana, Loki, les alertes et les sauvegardes ; l'équipe DEV fournit les points de mesure.

| Cible V1 | Seuil | Mesure |
| --- | --- | --- |
| Exécution d'un ordre | < 1 s du clic à la confirmation (p95) | Métrique `order_latency_seconds` |
| Réplication copy trading | < 1 s entre l'ordre source et l'ordre copié (p95) | Colonne `copy_executions.latence` et métrique |
| Prix affiché | < 1 s après réception par MT5 | Métrique `price_push_lag_seconds` |
| Charge | 50 utilisateurs, 10 bots et 20 copies en même temps, 0 erreur | Test k6 |
| Disponibilité | Services sans état, 2 instances minimum, reprise < 1 min | Test de panne |

«complet» Cibles de production : ordre exécuté en moins de 300 ms, prix poussé en moins de 100 ms côté serveur, 10 000 utilisateurs connectés au lancement, disponibilité de 99,9 %, aucun ordre perdu.

| Sujet | V1 | «complet» |
| --- | --- | --- |
| Journaux techniques (Loki) | JSON avec identifiant de corrélation, centralisés dans Loki, conservés 30 jours ; servent au diagnostic, pas de preuve | Durée de conservation à fixer avec l'équipe SRC |
| Journal d'audit (`audit_log`, en base) | Actions sensibles (suspensions, changements de symboles, connexions au back-office) ; ajout seul, un trigger refuse toute modification ; conservé 30 jours | Inaltérable, conservé 5 ans (DEV-REG-02) |
| Alertes | Toute panne déclenche une alerte en moins de 2 minutes (Grafana, équipe SRC) | Idem, astreinte |
| Sauvegarde de la base | Chaque nuit, copie chiffrée hors du serveur | Continue (journaux de transactions) + copie hors site immuable |
| Sauvegarde des serveurs | Points de contrôle Hyper-V | Images régulières |
| Reprise | Restauration de la base démontrée en recette ; une sauvegarde ne compte que si elle a été restaurée | Plan de reprise après sinistre testé |

---

## 6. Sécurité

### 6.1 Authentification et autorisations

- **Authentification** par Keycloak : OIDC Authorization Code + PKCE, TOTP obligatoire dès la première connexion, blocage de 15 minutes après 5 échecs, alerte e-mail sur un nouvel appareil. Aucun mot de passe ne transite par nos services.
- **Autorisation à deux niveaux** : la passerelle vérifie le jeton et le rôle sur chaque route ; chaque service revérifie le rôle et la **propriété** de la ressource (un trader n'accède qu'à ses comptes, ses copies et ses bots).
- **Rôles Keycloak** : `trader` (tout utilisateur inscrit), `provider` (ajouté quand le trader publie un profil), `admin`. «complet» `conformite`, `risque`.

### 6.2 Matrice des droits

✓ : autorisé ; « les siens » : seulement sur ses propres ressources ; — : interdit.

| Action | Visiteur | Trader | Fournisseur | Administrateur |
| --- | --- | --- | --- | --- |
| Voir l'accueil et les prix publics | ✓ | ✓ | ✓ | ✓ |
| S'inscrire | ✓ | — | — | — |
| Créer, réinitialiser, exporter un compte démo (5 au maximum) | — | les siens | les siens | — |
| Passer, modifier, clôturer des ordres | — | les siens | les siens | — |
| Consulter l'analyse d'un compte | — | les siens | les siens | lecture, depuis la fiche utilisateur |
| Publier ou retirer un profil fournisseur | — | ✓ (devient fournisseur) | le sien | — |
| Consulter le catalogue et copier un fournisseur | — | ✓ | ✓ | — |
| Arrêter une copie | — | les siennes | les siennes (en tant que copieur) | suspendre n'importe laquelle |
| Activer, arrêter un bot | — | les siens | les siens | suspendre n'importe lequel |
| Notifications et préférences | — | les siennes | les siennes | les siennes |
| Supprimer son compte | — | ✓ | ✓ | — |
| Back-office : utilisateurs, symboles, tableau de bord | — | — | — | ✓ |
| Suspendre ou réactiver un utilisateur | — | — | — | ✓ (tracé dans l'audit) |
| Consulter le journal d'audit | — | — | — | ✓ |
| «complet» Valider un KYC ou un retrait | — | — | — | rôle `conformite`, double validation |

Règles : le fournisseur garde tous les droits du trader. L'administrateur ne passe jamais d'ordre à la place d'un client. Un fournisseur ne peut pas arrêter la copie d'un copieur ; seul le retrait de son profil arrête toutes ses copies.

### 6.3 Protection des données et secrets

| Sujet | Mesure | Où |
| --- | --- | --- |
| Authentification | OIDC Authorization Code + PKCE, TOTP obligatoire, blocage 15 min après 5 échecs | Keycloak |
| Jetons | Signature, expiration et audience vérifiées sur chaque requête ; sur le WebSocket, jeton envoyé dans le premier message et jamais dans l'URL, connexion fermée (code `4401`) à l'expiration sans renouvellement | Passerelle |
| Autorisation | Rôle vérifié par la passerelle, puis rôle et propriété du compte revérifiés par chaque service | Passerelle, services |
| Entrées | Validation de toutes les entrées (DTO + class-validator), requêtes SQL paramétrées via l'ORM | Services |
| Débit | 10 ordres par seconde et par compte, 100 requêtes par minute et par IP sur les routes publiques ; compteurs partagés dans Redis entre les 2 instances | Passerelle, Redis |
| Navigateur | En-têtes CSP et HSTS, CORS limité au domaine de la plateforme | Passerelle, Nginx |
| Secrets | Variables d'environnement ou secrets Docker, jamais dans le dépôt ; `.env.example` sans valeur | Tous |
| Dépendances | `npm audit` et Trivy sur les images en CI ; référence OWASP Top 10 | CI |
| Back-office | Rôle `admin`, accès réseau restreint, chaque action tracée | Passerelle, audit |
| Identifiants MT5 | Affichés une seule fois, seul le login est stocké | svc-trading |

«complet» En plus : données personnelles et documents KYC chiffrés au repos et réservés au rôle conformité ; aucune donnée de carte chez nous, seulement les jetons du prestataire ; double validation et audit pour les retraits et les actions sensibles ; nouvelle saisie du TOTP avant un retrait, un changement de moyen de paiement ou la signature d'un mandat ; test d'intrusion externe avant le lancement puis chaque année.

### 6.4 RGPD

| Point | V1 démo |
| --- | --- |
| Données personnelles collectées | E-mail ; identifiant Keycloak ; adresse IP et appareil (alertes de sécurité, journal d'audit). Les données de trading sont fictives |
| Finalité et base légale | Fournir le service de démonstration (exécution du service demandé) ; sécurité du compte (intérêt légitime) |
| Minimisation | Ni nom, ni téléphone, ni adresse en V1 ; mot de passe et TOTP chez Keycloak ; seul le login MT5 est stocké |
| Durées de conservation | Données du compte : tant que le compte existe ; journaux techniques et audit : 30 jours |
| Droit d'accès et de portabilité | `GET /me` et export CSV de l'historique (CPT-03) |
| Droit de rectification | Changement d'e-mail par Keycloak |
| Droit à l'effacement | `DELETE /me` (DEV-AUTH-03) : suppression de l'utilisateur, de ses comptes démo et de ses données ; dans l'audit, l'auteur devient anonyme |
| Hébergement et sous-traitants | Serveurs de l'école ; service d'envoi d'e-mails ; MetaApi en développement, avec des comptes de test seulement |
| Sécurité | Section 6.3 : HTTPS, accès par rôle, secrets hors du dépôt |

«complet» : registre des traitements, données KYC et documents d'identité chiffrés au repos et réservés au rôle conformité, conservation réglementaire (audit et relevés 5 ans), hébergement dans l'UE, aucune donnée de carte chez nous (jetons du prestataire).

### 6.5 Analyse des risques OWASP Top 10

Référence : OWASP Top 10, édition 2021. Niveau de risque estimé pour la plateforme, après les mesures.

| Risque OWASP | Exemple sur la plateforme | Mesures | Risque résiduel |
| --- | --- | --- | --- |
| A01 Contrôle d'accès défaillant | Lire ou trader sur le compte d'un autre en changeant l'identifiant dans l'URL | Rôle vérifié par la passerelle, propriété revérifiée par chaque service, tests d'intégration sur les accès interdits | Faible |
| A02 Défaillances cryptographiques | Interception des jetons ou des identifiants MT5 | HTTPS partout (TLS 1.2 minimum), HSTS, mots de passe MT5 jamais stockés ; «complet» chiffrement au repos | Faible |
| A03 Injection | Injection SQL dans un filtre, script dans une description de profil | DTO validés (class-validator), requêtes paramétrées par l'ORM, React échappe l'affichage, CSP | Faible |
| A04 Conception non sécurisée | Double ordre par double clic, bot qui perd sans limite | Idempotence, limites de débit, perte maximale obligatoire, arrêt après 3 plantages ; «complet» double validation des retraits | Faible |
| A05 Mauvaise configuration | Port de base de données ouvert, mode debug en production | Pare-feu refus par défaut (SRC), images minimales, en-têtes CSP et HSTS, configuration par environnement | Moyen (dépend de l'infrastructure) |
| A06 Composants vulnérables | Faille dans une dépendance npm ou une image Docker | npm audit, Trivy et Dependabot en CI ; aucune vulnérabilité critique acceptée | Moyen |
| A07 Authentification défaillante | Vol de mot de passe, force brute | Keycloak, TOTP obligatoire, blocage après 5 échecs, alerte nouvel appareil | Faible |
| A08 Intégrité du logiciel et des données | Image modifiée, webhook falsifié | Branche `main` protégée, revue obligatoire, images taguées par SHA ; «complet» webhooks signés et liste blanche d'IP | Faible |
| A09 Journalisation insuffisante | Suspension ou action d'administrateur sans trace | `audit_log` en ajout seul, journaux centralisés, alerte en moins de 2 minutes | Faible |
| A10 Falsification de requête côté serveur (SSRF) | Faire appeler une adresse interne au serveur | Aucun appel vers une URL fournie par l'utilisateur ; destinations fixées par configuration ; sorties filtrées par le pare-feu | Faible |

Vérification : scan OWASP ZAP sur la recette, test d'intrusion par l'équipe SRC avant la soutenance.

---

## 7. Qualité et maintenance

### 7.1 Stratégie de tests

| Niveau | Outil | Cible |
| --- | --- | --- |
| Unitaires | Vitest (TypeScript), `cargo test` (Rust) | 70 % de couverture sur les calculs : marge, statistiques, volumes de copie, règles des bots |
| Intégration | Testcontainers (PostgreSQL, Redis) + `FakeMt5Gateway` | Chaque route de l'API, cas nominal et erreurs |
| Contrat | Validation du schéma OpenAPI en CI | Aucune rupture non versionnée |
| Bout en bout | Playwright | Inscription + TOTP, ordre, copie, bot |
| Charge | k6 | Scénario des exigences non fonctionnelles |
| Sécurité | npm audit, Trivy, OWASP ZAP | 0 vulnérabilité critique |

Chaque pull request doit garder la CI verte ; un bug corrigé reçoit un test qui le reproduit.

### 7.2 Cahier de recette

Les critères d'acceptation de la V1 deviennent les cas de recette. Ils sont exécutés en recette puis devant le jury ; la colonne **Équipe** indique qui prépare la preuve.

| # | Cas de recette | Résultat attendu | Preuve | Équipe | État |
| --- | --- | --- | --- | --- | --- |
| R01 | Un visiteur s'inscrit en HTTPS, active le TOTP, crée un compte démo et passe un ordre sur XAUUSD (S1, S2) | Compte à 10 000 €, ordre exécuté, position affichée | Test Playwright + démonstration | DEV + SRC | À exécuter |
| R02 | Le prix et le P&L évoluent sans recharger la page | Mise à jour en moins de 1 s | Métrique `price_push_lag_seconds` | DEV | À exécuter |
| R03 | Un compte copieur réplique l'ouverture et la clôture d'une position du fournisseur (S3) | Réplication en moins de 1 s | `copy_executions.latency_ms` | DEV | À exécuter |
| R04 | La page d'analyse affiche courbe d'équité, drawdown maximal, taux de réussite et profit factor | Valeurs justes sur un jeu de trades connu | Tests unitaires sur le jeu de référence | DEV | À exécuter |
| R05 | Un bot passe des ordres et s'arrête seul à sa perte maximale journalière (S4) | État « Arrêtée par le système », journal à jour | Test bout en bout + journal du bot | DEV | À exécuter |
| R06 | 50 utilisateurs, 10 bots et 20 copies tournent ensemble | Aucune erreur, cibles de performance tenues | Rapport k6 | DEV + SRC | À exécuter |
| R07 | L'API est documentée et la CI est verte sur `main` | OpenAPI valide, pipeline vert | GitHub Actions | DEV | À exécuter |
| R08 | Un double clic sur « Acheter » | Une seule position créée | Test d'intégration de l'idempotence | DEV | À exécuter |
| R09 | Un administrateur suspend un utilisateur (S5) | Trading coupé sur MT5, copies et bots arrêtés, trace dans l'audit, trader notifié | Test bout en bout | DEV | À exécuter |
| R10 | Un service est arrêté pendant l'utilisation | Reprise en moins d'une minute, aucun ordre perdu | Test de panne | DEV + SRC | À exécuter |
| R11 | Une panne survient ; la base est restaurée depuis la sauvegarde de la nuit | Alerte en moins de 2 minutes, restauration réussie | Démonstration | SRC | À exécuter |
| R12 | Contrôle d'accessibilité du terminal de trading | Contraste AA, ticket d'ordre utilisable au clavier, signes + et − | Audit axe / Lighthouse | DEV | À exécuter |

### 7.3 Conventions de code

- **TypeScript en mode strict** partout ; ESLint + Prettier, vérifiés en CI ; `rustfmt` et `clippy` pour le pont, vérifiés en CI.
- **Nommage** : classes en `PascalCase`, variables et fonctions en `camelCase`, fichiers en `kebab-case`, tables et colonnes en `snake_case`, routes REST en `kebab-case` au pluriel (`/copy-subscriptions`).
- **Langue** : documentation en français ; code, diagrammes de conception (classes, séquences, MCD, MLD), base de données et API en anglais (décision du 11/12/2026).
- **Structure d'un service NestJS** : un module par domaine, avec contrôleur, service, dépôt et DTO ; aucune règle métier dans les contrôleurs.
- **Types partagés** (événements, DTO communs) dans `packages/shared`, jamais copiés d'un service à l'autre.
- **Configuration** uniquement par variables d'environnement, documentées dans `.env.example` sans valeur.
- **Erreurs** : codes métier en majuscules (`INSUFFICIENT_MARGIN`), réponses au format RFC 9457.

### 7.4 Gestion de versions et revues de code

Règles Git : branche `main` protégée, une branche par ticket Jira, pull request relue par une autre personne, Conventional Commits, versions sémantiques. Aucune fusion sans CI verte.

- **Branches** : `main` (protégée), une branche par ticket nommée `type/KAN-numéro-description` (ex. `feat/KAN-14-ticket-ordre`).
- **Pull request** : description, lien vers le ticket Jira, captures si l'écran change ; relue par une autre personne de l'équipe ; CI verte obligatoire.
- **Documentation** : toute modification de ce dossier, des diagrammes ou de l'OpenAPI passe aussi par une pull request.

### 7.5 Installation et mise à jour

> **En attente — création du monorepo (ticket KAN-10).** Les commandes ci-dessous décrivent la procédure cible ; elles seront vérifiées et mises à jour dès que le dépôt de code existe.

**Prérequis** : Git, Docker Desktop (ou Docker Engine + Compose), Node.js LTS, chaîne Rust stable (`rustup`) pour travailler sur le pont, avec les outils de build C++ de Visual Studio pour la couche API Manager sous Windows.

```bash
# 1. Récupérer le code
git clone https://github.com/SDV-B3-Dev-Projet-d-etude/<depot-du-code>.git
cd <depot-du-code>

# 2. Configurer : copier le modèle puis remplir les valeurs (jamais commitées)
cp .env.example .env
#    MT5_GATEWAY_MODE=fake      -> faux MT5 en mémoire
#    MT5_GATEWAY_MODE=metaapi   -> MetaApi (clé personnelle dans .env)

# 3. Démarrer l'infrastructure locale : PostgreSQL + TimescaleDB, Redis,
#    Keycloak avec import automatique du realm
docker compose up -d

# 4. Installer les dépendances, appliquer les migrations, lancer en développement
npm install
npm run db:migrate
npm run dev
```

**Mise à jour d'un environnement** (recette, démo) : la CI publie des images taguées ; sur le serveur, `docker compose pull` puis `docker compose up -d`. Les migrations s'appliquent au démarrage. **Retour arrière** : redéployer le tag précédent ; les migrations sont écrites pour ne jamais casser la version précédente (ajout de colonnes avant suppression).

---

## 8. Risques et points ouverts

### 8.1 Matrice des risques du projet

Matrice rédigée par Lucas Molendi et mise en forme pour ce dossier ; reformulation validée par Lucas. Les risques R08 à R10 ont été ajoutés à la rédaction et validés par l'équipe.

Criticité = probabilité × impact : **Élevée** à traiter en priorité, **Moyenne** à surveiller à chaque sprint, **Faible** à accepter.

| # | Risque | Probabilité | Impact | Criticité | Prévention | Action si le risque survient |
| --- | --- | --- | --- | --- | --- | --- |
| R01 | Panne de courant ou de matériel | Faible | Faible : temps de travail réduit (batterie vide) | Faible | Ordinateur chargé ; travail poussé régulièrement sur le dépôt distant | Travailler sur batterie ou sur un autre poste, reprendre depuis le dépôt |
| R02 | Mauvaise communication | Moyenne : informations perdues dans des échanges privés | Moyen : fonctionnalité manquante ou point bloquant pour une équipe | Moyenne | Conversation commune DEV + SRC ; Jira comme référence | Fixer tôt les grandes lignes et les besoins de chacun ; reporter dans le groupe toute information échangée ailleurs |
| R03 | Conflit dans l'équipe DEV | Faible à moyenne | Fort : projet ralenti ou à l'arrêt, communication rompue | Moyenne | Charte de bonne entente, communication non violente, rétrospective à chaque sprint | Médiation par une personne extérieure (référent pédagogique) |
| R04 | Tension entre les équipes DEV et SRC | Élevée : attente de réponses et d'informations côté SRC | Moyen : relation et collaboration dégradées | Élevée | Points d'avancement réguliers, délais de réponse convenus, patience | Réunion pour remettre à plat les attentes ; référent pédagogique si le blocage persiste |
| R05 | Conflit dans l'équipe SRC | Faible | Moyen : leur ralentissement peut nous bloquer | Faible | Suivre leur avancement aux points communs | Proposer notre aide ou une médiation extérieure si le projet commun est bloqué |
| R06 | Retard ou blocage côté SRC (serveurs, MT5, déploiement) | Élevée | Fort : tests impossibles, déploiement bloqué, décisions retardées | Élevée | Points d'avancement entre les deux équipes ; partage des outils de cadrage, d'organisation et des comptes rendus ; développement sur MetaApi et le faux MT5 sans attendre | Relance avec une échéance précise ; aide sur les points bloquants ; référent pédagogique si nécessaire |
| R07 | Quota des outils d'IA dépassé | Moyenne : peut toucher chacun et se répéter | Moyen : développement ralenti | Moyenne | Abonnements adaptés, prompts optimisés | Changer d'outil ; ne pas dépendre de l'IA : chaque ligne de code est comprise et relue |
| R08 | Licence MT5 ou accès API Manager non fournis à temps | Moyenne | Fort : démonstration et test de charge compromis | Élevée | Interface `Mt5Gateway`, MetaApi et faux MT5 | Démonstration sur MetaApi, test de charge sur le faux MT5 |
| R09 | Absence prolongée d'un membre de l'équipe | Moyenne | Moyen : tickets bloqués | Moyenne | Revues de code croisées, documentation dans le dépôt, pas de partie connue d'une seule personne | Redistribuer ses tickets au sprint planning |
| R10 | Charge sous-estimée avant la soutenance | Moyenne | Fort : fonctionnalités P1 non terminées | Élevée | Priorités P1/P2/P3, vélocité suivie à chaque sprint | Recentrer le sprint sur les critères d'acceptation (P1) |

### 8.2 Points ouverts

| # | Sujet | À trancher avec | Impact |
| --- | --- | --- | --- |
| 1 | Licence du serveur MT5 et identifiants API Manager | Équipe SRC | Sans eux, la V1 reste sur MetaApi (2 comptes) et le faux MT5 ; le test de charge à 50 utilisateurs n'est pas faisable |
| 2 | Flux DMZ → Applications : le cahier réseau ouvre 443 et 8080, le cahier dev fait passer la passerelle en HTTP sur 3000 | Équipe SRC | Configuration de Nginx et du pare-feu |
| 3 | Accès des traders au serveur MT5 avec leur propre terminal (identifiants affichés par DEV-CPT-01) | Équipe SRC | Le serveur MT5 devrait alors être joignable depuis Internet, au-delà de 80 et 443 |
| 4 | Ports 3001 à 3005 attribués aux services | Équipe SRC | Matrice des flux, docker-compose |
| 5 | ~~ORM : Prisma ou TypeORM~~ **Tranché le 11/12/2026** : TypeORM | Équipe DEV | — |
| 6 | Exécution des bots : service maison (choix de ce dossier) ou Expert Advisors | Équipe SRC | Hébergement des terminaux MT5 |
| 7 | «complet» Seuil de validation des retraits, prestataires KYC et paiement | Équipe produit | S6, service Conformité et paiements |
| 8 | Un seul hôte applicatif : si la VM s'arrête, les 2 instances de chaque service tombent ensemble | Équipe SRC | Un deuxième hôte applicatif est nécessaire pour réussir le test de panne des critères d'acceptation |
| 9 | ~~Colonnes nom et statut des comptes de trading, présentes dans l'OpenAPI mais pas dans le MLD ni le diagramme de classes~~ **Tranché le 11/12/2026** : `name` et `status` ajoutés au diagramme de classes, au MLD et au SQL | Équipe DEV | — |
| 10 | ~~Langue du code~~ **Tranché le 11/12/2026** : tout en anglais (classes, séquences, MCD, MLD, SQL, code), documentation en français | Équipe DEV | — |
| 11 | ~~Navigateurs pris en charge~~ **Tranché le 11/12/2026** : Google Chrome uniquement (deux dernières versions) | Équipe DEV | — |
| 12 | ~~Outil et responsable des maquettes~~ **Tranché le 11/12/2026** : Figma, maquettes des 5 écrans clés faites par Sulayman Canteau | Équipe DEV | — |
| 13 | Appel de l'API Manager MT5 depuis Rust : la bibliothèque est en C++, il faut une fine couche C++ exposée à Rust (FFI). À valider par un prototype au sprint 1 (connexion, création d'un compte démo, envoi d'un ordre) | Équipe DEV | Délai du pont MT5 ; repli possible sur C# / .NET 8 derrière la même interface `Mt5Gateway`, sans toucher aux services |

---

## 9. Annexes

Dans la version PDF de ce dossier (`DTAC.pdf`), toutes les annexes ci-dessous sont reproduites en entier (annexes A à K) pour une lecture hors ligne, et les liens du texte renvoient vers elles. Les adresses en ligne (dépôt GitHub, Figma, Jira) sont regroupées dans l'annexe K.

| Annexe | Fichier |
| --- | --- |
| Cas d'utilisation général et cas détaillés (diagrammes 01 à 06) | [diagrammes/](README.md#diagrammes-uml-mermaid) |
| Activités, états-transitions | [07-activites.md](diagrammes/07-activites.md), [08-etats-transitions.md](diagrammes/08-etats-transitions.md) |
| Séquences S1 à S6 | [09-sequence.md](diagrammes/09-sequence.md), [13](diagrammes/13-sequence-s1-inscription.md), [14](diagrammes/14-sequence-s2-ordre.md), [15](diagrammes/15-sequence-s5-suspension.md), [16](diagrammes/16-sequence-s6-depot-retrait.md) |
| Diagramme de classes | [10-classes.md](diagrammes/10-classes.md) |
| MCD, MLD | [17-mcd.md](diagrammes/17-mcd.md), [11-mld.md](diagrammes/11-mld.md) |
| Dictionnaire de données | [annexes/dictionnaire-de-donnees.md](annexes/dictionnaire-de-donnees.md) |
| Script SQL de création de la base | [annexes/schema.sql](annexes/schema.sql) |
| Diagramme de déploiement | [12-deploiement.md](diagrammes/12-deploiement.md) |
| Spécification OpenAPI | [api/openapi.yaml](api/openapi.yaml) |
| Dépôt Git et README | [SDV-B3-Dev-Projet-d-etude/Docs](https://github.com/SDV-B3-Dev-Projet-d-etude/Docs), [README.md](README.md) |
| Cahiers des charges | [cahiers-des-charges/](cahiers-des-charges/) |
| Maquettes des écrans clés | [maquettes/](maquettes/) (PNG) et [fichier Figma](https://www.figma.com/design/Ct1kY8jBIe6XzHIAOYgca2) |

Les diagrammes sont écrits en Mermaid : le fichier source est le fichier Markdown lui-même, et GitHub les affiche en image. Pour une version haute définition, chaque diagramme peut être exporté en SVG ou PNG avec Mermaid CLI (`npx @mermaid-js/mermaid-cli -i fichier.md -o fichier.svg`).
