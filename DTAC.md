# Dossier technique d'architecture (DTAC) — Plateforme de trading

| | |
| --- | --- |
| Projet | Projet d'étude B3 Développeur — Sup de Vinci Nantes (2026-2027) |
| Version | 0.1 — brouillon soumis à validation (pull request) |
| Date | 11/12/2026 |
| Équipe DEV | Sulayman Canteau (Product Owner), Paul Desplanques, Lucas Molendi, Primaël Adjovi, Esther Kodo |
| Périmètre | Produit complet ; la V1 démo est signalée, ce qui n'existe que dans le produit complet est marqué **«complet»** |

## Sommaire

1. [Objet du document](#1-objet-du-document)
2. [Vue d'ensemble de l'architecture](#2-vue-densemble-de-larchitecture)
3. [Composants applicatifs](#3-composants-applicatifs)
4. [Communications entre composants](#4-communications-entre-composants) — dont [4.1 API REST et temps réel](#41-api-rest-et-temps-réel)
5. [Données](#5-données)
6. [Cas d'utilisation détaillés](#6-cas-dutilisation-détaillés)
7. [Diagrammes de séquence](#7-diagrammes-de-séquence)
8. [Déploiement](#8-déploiement)
9. [Sécurité](#9-sécurité)
10. [Supervision et exploitation](#10-supervision-et-exploitation)
11. [Qualité, CI/CD et livraison](#11-qualité-cicd-et-livraison)
12. [Décisions d'architecture](#12-décisions-darchitecture)
13. [Points ouverts](#13-points-ouverts)

---

## 1. Objet du document

Le cahier des charges dit **quoi** construire ; ce dossier dit **comment** l'équipe DEV le construit : découpage en composants, échanges, données, déploiement, sécurité et supervision. Il ne répète pas les exigences : il y renvoie par leur identifiant (AUTH-01, TRD-03, CPY-05…).

Documents de référence :

| Document | Rôle pour ce dossier |
| --- | --- |
| [Cahier des charges — Développement](cahiers-des-charges/Cahier_des_charges_Developpement.pdf) | Exigences, architecture cible, API, scénarios S1 à S6, déploiement |
| [Cahier des charges — Réseau et infrastructure](cahiers-des-charges/Cahier_des_charges_Reseau_Infrastructure.pdf) | Zones, adressage, matrice des flux (équipe SRC) |
| [Cahier des charges commun](cahiers-des-charges/Cahier_des_charges_commun.pdf) | Vision, acteurs, organisation des deux équipes |
| [Diagrammes UML](README.md#diagrammes-uml-mermaid) | Cas d'utilisation, activités, états, séquences, classes, MLD, déploiement |

---

## 2. Vue d'ensemble de l'architecture

L'application se découpe en **5 services métier derrière une passerelle unique**. **Seul le pont MT5 parle au serveur MetaTrader 5**, qui exécute les ordres et tient les soldes. Le copy trading et les bots n'exécutent rien eux-mêmes : ils passent des ordres par le pont, avec les mêmes contrôles qu'un client.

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
- **Un seul langage métier (TypeScript)** ; .NET uniquement dans le pont, là où l'API Manager de MT5 l'impose.

---

## 3. Composants applicatifs

| Composant | Technologie | Port | Responsabilité | Exigences principales |
| --- | --- | --- | --- | --- |
| Application web | React, Vite, TypeScript, TanStack Query, Lightweight Charts | — (servie par Nginx) | 12 écrans, responsive 360 à 1440 px, thème sombre, mention « démonstration » | PRX-03, TRD-06, ANA-01 |
| trading-gateway | NestJS | 3000 | Validation du jeton, rôles, limitation de débit, routage, WebSocket `/ws/v1`, OpenAPI 3.1 | DEV-AUTH-02 |
| svc-trading | NestJS | 3001 | Utilisateurs, comptes démo, ordres, positions, historique | CPT-01 à 03, TRD-01 à 04 |
| svc-analyse | NestJS | 3002 | Instantanés chaque minute, statistiques, courbe d'équité | ANA-01 à 05, DEV-ANA-01 |
| svc-copy | NestJS | 3003 | Profils fournisseurs, abonnements, moteur de réplication | CPY-01 à 06, DEV-CPY-01/02 |
| svc-bots | NestJS | 3004 | Catalogue, instances, signaux, journal, redémarrage | BOT-01 à 05, DEV-BOT-01 |
| svc-notifications | NestJS | 3005 | Notifications in-app (WebSocket) et e-mail | NOT-01, NOT-02 |
| mt5-gateway | C# / .NET 8 | 5000 | Implémente `Mt5Gateway` sur l'API Manager ; seul composant qui parle à MT5 | DEV-TRD-01, BOT-03 |
| Keycloak | Keycloak (conteneur) | 8080 | Inscription, connexion OIDC + PKCE, TOTP, rôles `trader`, `provider`, `admin` | AUTH-01 à 05, DEV-AUTH-01 |
| «complet» Service Conformité et paiements | NestJS | à définir | KYC, questionnaire d'adéquation, dépôts et retraits, webhooks des prestataires | KYC-01 à 03, CPT-04, DEV-PAY-01/02 |

Les ports 3001 à 3005 suivent l'ordre des services ci-dessus : c'est une proposition à confirmer avec l'équipe SRC (voir [points ouverts](#13-points-ouverts)).

**Le pont MT5.** `Mt5Gateway` est une interface (voir le [diagramme de classes](diagrammes/10-classes.md)) avec trois implémentations, choisies par configuration :

| Implémentation | Usage |
| --- | --- |
| `FauxMt5Gateway` | Tests unitaires et d'intégration, en mémoire |
| `MetaApiGateway` | Développement, en attendant le serveur MT5 (2 comptes démo gratuits) |
| `ManagerApiGateway` | Recette, démo et production, sur le serveur MT5 de l'équipe SRC |

**Organisation du code** (monorepo) : `apps/web`, `apps/gateway`, `services/*`, `bridge-mt5` (code du service `mt5-gateway`), `packages/shared` (types partagés, dont la liste des événements).

---

## 4. Communications entre composants

| De → vers | Protocole | Contenu |
| --- | --- | --- |
| Navigateur → passerelle | HTTPS, REST `/api/v1` | Requêtes de l'utilisateur, jeton Bearer |
| Navigateur ↔ passerelle | WSS `/ws/v1` | Canaux `prices:{symbole}`, `account:{id}`, `positions:{id}`, `copy:{subscriptionId}`, `bot:{instanceId}`, `notifications` ; ping toutes les 20 s |
| Navigateur ↔ Keycloak | OIDC Authorization Code + PKCE | Connexion, TOTP, jetons |
| Passerelle → services | HTTP interne | Requêtes validées et routées |
| Services → pont MT5 | HTTP interne (port 5000) | Création de compte, ordres, lecture d'état |
| Pont MT5 → Redis Streams → services | Redis Streams | `deal.opened` et suivants, prix, événements de suspension |
| Services → PostgreSQL / Redis | Protocoles natifs | Données, cache, verrous |

Le contrat détaillé de l'API (routes, paramètres, schémas, codes de réponse) est le fichier [api/openapi.yaml](api/openapi.yaml) (OpenAPI 3.1, version 1.1.0). **Il fait foi pour les noms de routes** : il précise le tableau de routes du cahier des charges. Le résumé est en [4.1](#41-api-rest-et-temps-réel).

Règles d'échange communes :

- **Erreurs** au format RFC 9457 (`application/problem+json`) avec un code métier : `INSUFFICIENT_MARGIN`, `MARKET_CLOSED`, `MT5_UNAVAILABLE`…
- **Idempotence** : chaque ordre porte l'en-tête `Idempotency-Key` ; une même clé renvoie le résultat déjà enregistré sans créer de seconde position (DEV-TRD-02).
- **Pagination** par curseur (`?cursor=&limit=`, 100 au maximum) ; la réponse renvoie `nextCursor`, `null` à la dernière page.
- **Montants** en chaînes décimales (`"1250.50"`) pour éviter les erreurs d'arrondi ; dates en ISO 8601, en UTC.
- **Deux instances par service** : les messages WebSocket passent par Redis pub/sub pour atteindre le bon client, et une tâche qui ne doit tourner qu'une fois (instantané, bot, réplication) prend un verrou Redis.

Parcours d'un ordre copié (S3) : le fournisseur ouvre une position → MT5 la notifie au pont → le pont publie `deal.opened` dans Redis Streams → svc-copy calcule le volume de chaque copieur → il envoie un ordre par copieur au pont, avec une clé d'idempotence → le résultat est écrit dans `copy_executions` et poussé au copieur par WebSocket.


### 4.1 API REST et temps réel

Toutes les routes sont préfixées par `/api/v1` et passent par trading-gateway. Chaque requête porte le jeton Keycloak ; les routes `/admin` exigent le rôle `admin`.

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
| Exploitation | `/health`, `/metrics` | chaque service | Supervision (section 10) |

Points du contrat repris par les séquences :

- **États d'une copie ou d'un bot** (`RunStatus`) : `configured`, `active`, `restarting`, `stopped_by_system`, `stopped`, comme le diagramme d'états-transitions. Il n'y a pas d'état « en pause ».
- **Création d'un compte démo** : solde initial fixe de 10 000 € et levier du groupe MT5 ; le client ne choisit ni l'un ni l'autre.
- **Ordres** : un seul point d'entrée, `POST .../orders`, dont le corps varie selon le type (`market`, `limit`, `stop`) ; un refus renvoie son code métier dans `rejectCode`.
- **Erreurs** : `application/problem+json` avec le champ `code` (section 4).
- **Temps réel** : OpenAPI ne décrit pas les WebSocket ; le canal `wss://<domaine>/ws/v1` est documenté dans le fichier sous `GET /ws/v1` (connexion avec le même jeton, abonnement aux canaux de la section 4, messages JSON).
- **Serveurs** : développement sur `http://localhost:3000/api/v1` ; les domaines de recette et de démo restent à fixer par l'équipe SRC.

Toute modification du contrat passe par une pull request sur `api/openapi.yaml`, et la CI vérifie le schéma (section 11).
---

## 5. Données

PostgreSQL 16 stocke les utilisateurs, comptes, copies, bots, statistiques et une copie de l'historique. Les tables « série » (`account_snapshots`, `price_bars`) sont des hypertables TimescaleDB, avec des agrégats continus M1 → MN pour les bougies (PRX-04). Le modèle complet compte 21 tables : 14 en V1, 7 ajoutées par migration pour le produit complet, sans toucher aux tables de la V1.

- Classes, méthodes et interface du pont : [diagramme de classes](diagrammes/10-classes.md).
- Tables, clés primaires et étrangères : [MLD](diagrammes/11-mld.md).
- Migrations versionnées dans le dépôt, appliquées automatiquement au déploiement (ORM à choisir : voir [points ouverts](#13-points-ouverts)).
- `audit_log` : ajout seul, jamais modifié ; conservé 30 jours en démo, 5 ans en produit complet (DEV-REG-02).
- Identifiants MT5 : seul le login est stocké ; les mots de passe trader et investisseur sont affichés une seule fois (DEV-CPT-01).

---

## 6. Cas d'utilisation détaillés

Chaque cas est décrit en trois parties : le **scénario** nominal, les **écarts** (variantes et erreurs, numérotés d'après l'étape où ils surviennent) et les **règles** à respecter. Les diagrammes de ces cas restent disponibles dans le dossier [`diagrammes/`](diagrammes/).

### 6.1 S'inscrire et se connecter (TOTP)

Acteurs : Visiteur (inscription), Utilisateur inscrit (connexion). Systèmes : Keycloak, Service e-mail. Séquence : [S1](diagrammes/13-sequence-s1-inscription.md).

**Scénario**

1. Le visiteur clique sur « Créer un compte » ; l'application le redirige vers la page d'inscription Keycloak.
2. Il saisit son e-mail et un mot de passe ; Keycloak vérifie la politique de mot de passe.
3. Keycloak envoie un e-mail de confirmation par le service e-mail.
4. Le visiteur clique sur le lien : son adresse est confirmée.
5. Il se connecte : l'application lance le flux OIDC Authorization Code + PKCE vers Keycloak.
6. Il saisit son e-mail et son mot de passe sur la page Keycloak.
7. À la première connexion, Keycloak affiche un QR code ; l'utilisateur l'ajoute à son application d'authentification et saisit le premier code TOTP.
8. Keycloak renvoie un code d'autorisation, que l'application échange contre un jeton d'accès et un jeton de rafraîchissement.
9. La passerelle vérifie le jeton ; le service Trading crée l'utilisateur dans la base à sa première connexion (`User.creerDepuisJeton`).
10. L'utilisateur arrive sur « Mes comptes ».

**Écarts**

- 2a. Le mot de passe ne respecte pas la politique : Keycloak affiche la règle et redemande.
- 3a. L'e-mail n'est pas reçu ou le lien a expiré : l'utilisateur demande un nouvel e-mail (AUTH-05), retour à l'étape 4.
- 5a. L'adresse n'est pas confirmée : la connexion est refusée et le renvoi de l'e-mail est proposé.
- 6a. Mot de passe oublié : réinitialisation par e-mail via Keycloak (AUTH-05).
- 6b. Cinq échecs consécutifs : le compte est bloqué 15 minutes (AUTH-04).
- 7a. Connexions suivantes : pas de QR code, seul le code TOTP est demandé.
- 8a. Connexion depuis un appareil inconnu : un e-mail d'alerte « nouvel appareil » est envoyé (AUTH-04, NOT-01).
- À tout moment : l'utilisateur se déconnecte, ce qui ferme aussi sa session Keycloak (AUTH-05).

**Règles**

- Aucun mot de passe ne transite par nos services (DEV-AUTH-01).
- Le TOTP est obligatoire et enrôlé à la première connexion (AUTH-02).
- Tous les cas sauf l'inscription exigent une connexion avec TOTP.
- Les rôles `trader`, `provider` et `admin` sont définis dans Keycloak et vérifiés par la passerelle sur chaque route (DEV-AUTH-02).
- L'utilisateur peut demander la suppression de son compte et de ses comptes démo (DEV-AUTH-03, RGPD).

### 6.2 Analyser l'état de ses comptes

Acteur : Trader. Systèmes : Serveur MT5, Keycloak.

**Scénario**

1. Le trader connecté ouvre « Mes comptes » : il voit tous ses comptes démo (ANA-01).
2. Il choisit un compte : le tableau de bord affiche en temps réel le solde, l'équité, la marge, les positions et le P&L ouvert et réalisé (ANA-02), mis à jour par le canal WebSocket `account:{id}`.
3. Il ouvre l'analyse : la courbe d'équité et les statistiques s'affichent (ANA-03), calculées par `TradingAccount.getStats(periode)`.
4. Il choisit la période (jour, semaine, mois) : rendement, taux de réussite, gains et pertes moyens, profit factor, drawdown maximal et répartition par symbole sont recalculés pour cette période.

**Écarts**

- 1a. Le trader n'a aucun compte : la page l'invite à créer un compte démo.
- 2a. Le serveur MT5 ne répond pas : les dernières valeurs connues restent affichées avec un bandeau, et l'API renvoie `MT5_UNAVAILABLE`.
- 3a. Le compte n'a encore aucune position clôturée : les statistiques sont vides et un message l'explique.
- 3b. Le trader consulte l'historique paginé de ses opérations et l'exporte en CSV (CPT-03).
- 4a. Il compare deux comptes ou deux périodes, et exporte en CSV ou PDF (ANA-04, P3).
- 4b. «complet» Compte réel : il télécharge son relevé mensuel (DEV-REG-02).

**Règles**

- Un instantané de chaque compte (solde, équité, marge) est enregistré chaque minute (DEV-ANA-01).
- Les statistiques sont recalculées à chaque clôture de position (`AccountStats.calculer`, DEV-ANA-01).
- Les mêmes calculs servent aux profils fournisseurs et au suivi des bots (ANA-05).
- Un trader ne voit que ses propres comptes : contrôle d'appartenance sur chaque route `/accounts/{id}`.
- Les gains et pertes sont signalés par un signe + ou −, pas seulement par la couleur.
- Les indicateurs sont validés sur un jeu de trades connu (critère d'acceptation de la V1).

### 6.3 Passer et gérer des ordres

Acteur : Trader. Systèmes : Serveur MT5, Keycloak. Séquence : [S2](diagrammes/14-sequence-s2-ordre.md).

**Scénario**

1. Le trader choisit un compte et un symbole ; le prix s'affiche en temps réel (PRX-03).
2. Il remplit le ticket : type (marché, limite ou stop), sens, volume, et éventuellement SL et TP (TRD-01).
3. L'application envoie l'ordre avec une clé d'idempotence ; la passerelle vérifie le jeton et la limite de débit.
4. Le service vérifie que le compte lui appartient et que la marge est suffisante, puis appelle `TradingAccount.passerOrdre` ; le pont transmet l'ordre à MT5.
5. MT5 exécute l'ordre : la position s'affiche et une notification « ordre exécuté » est envoyée (NOT-01).
6. La marge utilisée, la marge libre, le niveau de marge et le P&L sont recalculés à chaque tick et poussés par WebSocket (TRD-03).
7. Le trader modifie le SL ou le TP, ou clôture la position totalement ou partiellement (TRD-02).

**Écarts**

- 1a. Le marché est fermé : le prix est figé, un bandeau « marché fermé » s'affiche et les boutons d'ordre sont désactivés (PRX-08).
- 2a. Le trader ajoute un trailing stop (TRD-01, P3).
- 3a. Plus de 10 ordres par seconde sur le compte : la passerelle refuse avec 429.
- 3b. Double clic ou requête rejouée : la même clé d'idempotence renvoie le résultat déjà enregistré, sans seconde position (DEV-TRD-02).
- 4a. Marge insuffisante : l'ordre est refusé avec `INSUFFICIENT_MARGIN` (422).
- 4b. Le pont MT5 est indisponible : l'ordre n'est pas envoyé et l'API renvoie `MT5_UNAVAILABLE`.
- 4c. «complet» Le contrôle de risque refuse l'ordre : limite d'exposition, compte bloqué ou levier ESMA dépassé (DEV-RSK-01).
- 6a. Le niveau de marge devient trop bas : MT5 déclenche l'appel de marge puis le stop-out, et notre service notifie le trader (TRD-04). «complet» Stop-out à 50 % et protection contre le solde négatif.

**Règles**

- Toute exécution passe par le pont MT5 : aucun service n'écrit lui-même une position (DEV-TRD-01).
- Chaque ordre porte une clé d'idempotence (DEV-TRD-02).
- Le levier dépend du groupe MT5 : 30:1 sur le forex majeur, 20:1 sur l'or (CPT-02).
- XAUUSD est disponible pour tous les comptes démo, au même prix (PRX-06).
- Moins d'une seconde entre le clic et la confirmation, au 95e centile.
- Les refus suivent le format RFC 9457 avec un code métier.

### 6.4 Publier son profil de fournisseur

Acteurs : Fournisseur (un trader), Trader copieur. Système : Keycloak.

**Scénario**

1. Le trader connecté choisit le compte à publier.
2. Il active le rôle fournisseur sur ce compte ; le rôle `provider` lui est attribué dans Keycloak (CPY-01, DEV-AUTH-02).
3. Il rédige la description de sa stratégie.
4. Les statistiques du profil sont calculées avec les mêmes règles que l'analyse de compte : performance, drawdown maximal, ancienneté, nombre de copieurs (CPY-01, ANA-05).
5. `ProviderProfile.publier` rend le profil visible dans le catalogue des fournisseurs.
6. Les traders consultent le catalogue, le trient, le filtrent et peuvent copier ce fournisseur.

**Écarts**

- 5a. Le compte est piloté par un bot : le profil porte un badge « bot » (BOT-05).
- 5b. «complet» Compte réel : le fournisseur définit son taux de commission (CPY-04) et accepte les règles d'information sur les performances.
- 7. Le fournisseur masque ou retire son profil (`ProviderProfile.retirer`) : toutes les copies en cours sont arrêtées et les copieurs sont notifiés (NOT-01).

**Règles**

- Le fournisseur est un trader qui a activé le rôle fournisseur : il garde tous les cas du trader.
- Le fournisseur n'arrête pas les copies une par une : seul le copieur arrête sa copie (CPY-05). Retirer le profil arrête toutes les copies.
- En V1 démo, la commission est calculée et affichée, mais jamais versée (CPY-06).

### 6.5 Suspendre un compte, une copie ou un bot

Acteurs : Administrateur ; «complet» Gestionnaire de risque. Trader notifié. Systèmes : Serveur MT5, Keycloak. Séquence : [S5](diagrammes/15-sequence-s5-suspension.md).

**Scénario**

1. L'administrateur se connecte avec TOTP au back-office, accessible seulement depuis le réseau autorisé.
2. Il recherche l'utilisateur, la copie ou le bot et consulte la fiche utilisateur : comptes, opérations, journal d'audit (BO-01).
3. Il choisit « Suspendre » et saisit le motif.
4. Selon la cible :
   - un utilisateur : `User.suspendre` suspend chacun de ses comptes, dont le trading est désactivé sur MT5, puis arrête ses copies et ses bots ;
   - une copie : `CopySubscription.arreterParSysteme` ;
   - un bot : `BotInstance.arreterParSysteme`.
5. L'action est tracée dans le journal d'audit (`AuditLog.tracer`).
6. Le trader est notifié par e-mail et dans l'application (NOT-01).

**Écarts**

- 4a. L'administrateur choisit aussi de clôturer les positions ouvertes.
- 4b. «complet» Compte réel : un deuxième responsable valide la suspension avant qu'elle soit exécutée.
- 7. L'administrateur lève la suspension d'un utilisateur : le trading est réactivé sur MT5 et la levée est tracée. Les copies et les bots arrêtés ne redémarrent pas seuls : le trader les relance.

**Règles**

- Chaque action d'un administrateur est tracée dans l'audit (DEV-BO-01).
- Une copie ou un bot suspendu passe à l'état « Arrêtée par le système » ([états-transitions](diagrammes/08-etats-transitions.md)).
- Les routes `/admin/*` exigent le rôle `admin` et un accès réseau restreint par l'équipe SRC.
- Le journal d'audit n'est jamais modifié ; il est conservé 30 jours en démo, 5 ans en produit complet (DEV-REG-02).

---

## 7. Diagrammes de séquence

Les six scénarios de référence du cahier des charges sont décrits en Mermaid. **Chaque message envoyé à un objet est une méthode du [diagramme de classes](diagrammes/10-classes.md)** : les participants `utilisateur : User`, `compte : TradingAccount`, `copie : CopySubscription`… sont des instances de ces classes, et `«interface» Mt5Gateway` est le pont MT5.

| Scénario | Diagramme | Méthodes du diagramme de classes utilisées |
| --- | --- | --- |
| S1 — Inscription et première connexion avec TOTP | [13-sequence-s1-inscription.md](diagrammes/13-sequence-s1-inscription.md) | `User.creerDepuisJeton`, `User.ouvrirCompte`, `Mt5Gateway.creerCompte` |
| S2 — Passer un ordre et suivre la position | [14-sequence-s2-ordre.md](diagrammes/14-sequence-s2-ordre.md) | `TradingAccount.passerOrdre`, `modifierPosition`, `cloturerPosition` ; `RiskLimit.verifier` «complet» ; `Notification.envoyer` ; `AccountStats.calculer` ; `Mt5Gateway.envoyerOrdre`, `modifierPosition`, `cloturerPosition`, `lireCompte` |
| S3 — Activer une copie et répliquer un ordre | [09-sequence.md](diagrammes/09-sequence.md) | `CopySubscription.activer`, `repliquer`, `arreter`, `arreterParSysteme` ; `CopyMandate.estValide` et `Commission.calculer` «complet» ; `TradingAccount.passerOrdre` ; `Mt5Gateway.envoyerOrdre` |
| S4 — Bot : signal, ordre et arrêt sur perte max | [09-sequence.md](diagrammes/09-sequence.md) | `BotInstance.demarrer`, `calculerSignal`, `journaliser`, `arreter`, `arreterParSysteme` ; `TradingAccount.passerOrdre` ; `Mt5Gateway.envoyerOrdre` |
| S5 — Suspension par un administrateur | [15-sequence-s5-suspension.md](diagrammes/15-sequence-s5-suspension.md) | `User.suspendre`, `leverSuspension` ; `TradingAccount.suspendre`, `leverSuspension`, `cloturerPosition` ; `CopySubscription.arreterParSysteme` ; `BotInstance.arreterParSysteme` ; `AuditLog.tracer` ; `Notification.envoyer` ; `Mt5Gateway.desactiverTrading`, `reactiverTrading`, `cloturerPosition` |
| S6 — Dépôt et retrait «complet» | [16-sequence-s6-depot-retrait.md](diagrammes/16-sequence-s6-depot-retrait.md) | `TradingAccount.deposer`, `demanderRetrait` ; `PaymentMethod.verifier` ; `Transaction.confirmer`, `valider` ; `AuditLog.tracer` ; `Mt5Gateway.crediter`, `debiter`, `lireCompte` |

Méthodes du diagramme de classes qui n'interviennent dans aucun des six scénarios de référence, et le cas où elles servent :

| Méthode | Cas où elle sert |
| --- | --- |
| `TradingAccount.getStats` | Analyser l'état de ses comptes (6.2) |
| `TradingAccount.reinitialiser` | Réinitialiser un compte démo (CPT-01) |
| `User.supprimer` | Supprimer son compte (DEV-AUTH-03) |
| `ProviderProfile.publier`, `retirer` | Publier ou retirer son profil de fournisseur (6.4) |
| `CopyMandate.revoquer` | «complet» Révoquer le mandat de copie (CPY-07) |

---

## 8. Déploiement

Le diagramme complet est dans [12-deploiement.md](diagrammes/12-deploiement.md) (réalisé par Paul Desplanques). L'équipe SRC installe les nœuds ; l'équipe DEV livre les artefacts.

| Nœud (zone) | Environnement | Artefacts déployés | Ports |
| --- | --- | --- | --- |
| Poste client | Navigateur web | Application web React | — |
| Reverse proxy (DMZ) | VM Linux, Nginx, certificat TLS | Configuration Nginx, fichiers statiques du front | 80 (redirige), 443 (HTTPS, WSS) |
| Hôte applicatif (Applications) | VM Linux, Docker Compose | trading-gateway, 5 services, conteneur Keycloak | 3000, 3001 à 3005, 8080 — internes |
| Serveur MT5 (Applications) | VM Windows Server | Serveur MetaTrader 5 démo, mt5-gateway (.NET 8) | API Manager, 5000 — internes |
| Hôte données (Données) | VM Linux, Docker | PostgreSQL 16 + TimescaleDB, Redis 7 | 5432, 6379 — internes |
| Hôte supervision (Administration) | VM Linux, Docker | Prometheus, Grafana, Loki, sauvegarde | 9090, 3000, 3100 — VPN uniquement |

| Environnement | Où | Particularité |
| --- | --- | --- |
| Développement | Poste de chaque développeur, docker-compose local | MT5 remplacé par MetaApi ou par le faux MT5 |
| Recette | Infrastructure de l'équipe SRC | Déploiement automatique à chaque fusion sur `main` |
| Démo (V1) | Infrastructure de l'équipe SRC | Déploiement sur validation manuelle ; utilisé en soutenance |
| «complet» Production | Hébergeur dans l'UE, deux zones de disponibilité | Orchestrateur de conteneurs, MT5 démo et réel séparés, anti-DDoS et WAF, bases répliquées |

Systèmes externes : source de prix XAUUSD (sortie 443), service d'envoi d'e-mails (sortie 587), MetaApi en développement (sortie 443). «complet» Prestataires KYC et de paiement : API sortante en 443, webhooks entrants en 443 depuis leurs adresses IP.

---

## 9. Sécurité

| Sujet | Mesure | Où |
| --- | --- | --- |
| Authentification | OIDC Authorization Code + PKCE, TOTP obligatoire, blocage 15 min après 5 échecs | Keycloak |
| Jetons | Signature, expiration et audience vérifiées sur chaque requête | Passerelle |
| Autorisation | Rôle vérifié par la passerelle, puis rôle et propriété du compte revérifiés par chaque service | Passerelle, services |
| Entrées | Validation de toutes les entrées (DTO + class-validator), requêtes SQL paramétrées via l'ORM | Services |
| Débit | 10 ordres par seconde et par compte, 100 requêtes par minute et par IP sur les routes publiques | Passerelle |
| Navigateur | En-têtes CSP et HSTS, CORS limité au domaine de la plateforme | Passerelle, Nginx |
| Secrets | Variables d'environnement ou secrets Docker, jamais dans le dépôt ; `.env.example` sans valeur | Tous |
| Dépendances | `npm audit` et Trivy sur les images en CI ; référence OWASP Top 10 | CI |
| Back-office | Rôle `admin`, accès réseau restreint, chaque action tracée | Passerelle, audit |
| Identifiants MT5 | Affichés une seule fois, seul le login est stocké | svc-trading |

«complet» En plus : données personnelles et documents KYC chiffrés au repos et réservés au rôle conformité ; aucune donnée de carte chez nous, seulement les jetons du prestataire ; double validation et audit pour les retraits et les actions sensibles ; nouvelle saisie du TOTP avant un retrait, un changement de moyen de paiement ou la signature d'un mandat ; test d'intrusion externe avant le lancement puis chaque année.

---

## 10. Supervision et exploitation

Chaque service expose `/health` et `/metrics` (format Prometheus) et écrit des journaux JSON avec un identifiant de corrélation. L'équipe SRC fournit Prometheus, Grafana, Loki, les alertes et les sauvegardes ; l'équipe DEV fournit les points de mesure.

| Cible V1 | Seuil | Mesure |
| --- | --- | --- |
| Exécution d'un ordre | < 1 s du clic à la confirmation (p95) | Métrique `order_latency_seconds` |
| Réplication copy trading | < 1 s entre l'ordre source et l'ordre copié (p95) | Colonne `copy_executions.latence` et métrique |
| Prix affiché | < 1 s après réception par MT5 | Métrique `price_push_lag_seconds` |
| Charge | 50 utilisateurs, 10 bots et 20 copies en même temps, 0 erreur | Test k6 |
| Disponibilité | Services sans état, 2 instances minimum, reprise < 1 min | Test de panne |

«complet» Cibles de production : ordre exécuté en moins de 300 ms, prix poussé en moins de 100 ms côté serveur, 10 000 utilisateurs connectés au lancement, disponibilité de 99,9 %, aucun ordre perdu.

---

## 11. Qualité, CI/CD et livraison

| Niveau | Outil | Cible |
| --- | --- | --- |
| Unitaires | Vitest (TypeScript), xUnit (C#) | 70 % de couverture sur les calculs : marge, statistiques, volumes de copie, règles des bots |
| Intégration | Testcontainers (PostgreSQL, Redis) + `FauxMt5Gateway` | Chaque route de l'API, cas nominal et erreurs |
| Contrat | Validation du schéma OpenAPI en CI | Aucune rupture non versionnée |
| Bout en bout | Playwright | Inscription + TOTP, ordre, copie, bot |
| Charge | k6 | Scénario des exigences non fonctionnelles |
| Sécurité | npm audit, Trivy, OWASP ZAP | 0 vulnérabilité critique |

Pipeline GitHub Actions, sur chaque pull request puis sur `main` : lint et formatage → tests unitaires et d'intégration → build des images Docker et scan Trivy → publication dans le registre (tag de version + SHA du commit) → déploiement automatique en recette → tests Playwright sur la recette. Le déploiement en démo se fait sur validation manuelle.

Règles Git : branche `main` protégée, une branche par ticket Jira, pull request relue par une autre personne, Conventional Commits, versions sémantiques. Aucune fusion sans CI verte.

Livraison à l'équipe SRC : un `docker-compose.yml` par environnement, un `.env.example`, la liste des ports et des flux de chaque service, l'export JSON du realm Keycloak, et une procédure de retour arrière (redéploiement du tag précédent).

---

## 12. Décisions d'architecture

| # | Décision | Pourquoi | Alternative écartée |
| --- | --- | --- | --- |
| D1 | Passerelle unique NestJS devant 5 services | Un seul point de contrôle du jeton, des rôles et du débit | Exposer chaque service |
| D2 | Pont MT5 derrière l'interface `Mt5Gateway` | Développer sans serveur MT5 (MetaApi, faux MT5), puis basculer sur l'API Manager sans toucher aux services | Appeler MT5 depuis chaque service |
| D3 | TypeScript partout, .NET seulement dans le pont | Un seul langage pour l'équipe ; l'API Manager MT5 est une bibliothèque Windows | Tout en .NET |
| D4 | Keycloak pour l'identité | OIDC, PKCE et TOTP standard, aucun mot de passe chez nous | Authentification maison |
| D5 | PostgreSQL + TimescaleDB, MT5 source de vérité | Une seule base pour le registre et les séries temporelles | Base de séries temporelles séparée |
| D6 | Redis Streams pour les événements | Suffit pour la V1, déjà présent pour le cache | Kafka, gardé pour plus tard |
| D7 | Copy trading et bots en services maison | MT5 ne fournit pas le copy trading clé en main pour un broker | Expert Advisors dans des terminaux MT5 |
| D8 | Services sans état, 2 instances | Reprise en moins d'une minute | Une instance par service |

---

## 13. Points ouverts

| # | Sujet | À trancher avec | Impact |
| --- | --- | --- | --- |
| 1 | Licence du serveur MT5 et identifiants API Manager | Équipe SRC | Sans eux, la V1 reste sur MetaApi (2 comptes) et le faux MT5 ; le test de charge à 50 utilisateurs n'est pas faisable |
| 2 | Flux DMZ → Applications : le cahier réseau ouvre 443 et 8080, le cahier dev fait passer la passerelle en HTTP sur 3000 | Équipe SRC | Configuration de Nginx et du pare-feu |
| 3 | Accès des traders au serveur MT5 avec leur propre terminal (identifiants affichés par DEV-CPT-01) | Équipe SRC | Le serveur MT5 devrait alors être joignable depuis Internet, au-delà de 80 et 443 |
| 4 | Ports 3001 à 3005 attribués aux services | Équipe SRC | Matrice des flux, docker-compose |
| 5 | ORM : Prisma ou TypeORM | Équipe DEV | Migrations |
| 6 | Exécution des bots : service maison (choix de ce dossier) ou Expert Advisors | Équipe SRC | Hébergement des terminaux MT5 |
| 7 | «complet» Seuil de validation des retraits, prestataires KYC et paiement | Équipe produit | S6, service Conformité et paiements |
| 8 | Un seul hôte applicatif : si la VM s'arrête, les 2 instances de chaque service tombent ensemble | Équipe SRC | Un deuxième hôte applicatif est nécessaire pour réussir le test de panne des critères d'acceptation |
