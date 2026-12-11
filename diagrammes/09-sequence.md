# Diagrammes de séquence S3 et S4 — Copy trading et bot de trading

Scénarios S3 et S4 du cahier des charges de développement.

- Les messages envoyés aux objets sont les méthodes du [diagramme de classes](10-classes.md) : `activer`, `repliquer`, `arreter`, `arreterParSysteme` de `CopySubscription` ; `demarrer`, `calculerSignal`, `journaliser`, `arreter`, `arreterParSysteme` de `BotInstance` ; `estValide` de `CopyMandate` et `calculer` de `Commission` (produit complet) ; `passerOrdre` de `TradingAccount` ; `envoyerOrdre` de `Mt5Gateway`.
- Le copy trading et les bots n'exécutent rien eux-mêmes : ils passent des ordres sur le compte, qui les envoie au pont avec les mêmes contrôles qu'un client (BOT-03, DEV-TRD-01).
- Blanc «complet» : mandat de copie (CPY-07) et commission versée chaque mois (CPY-04), produit complet uniquement. En V1 démo, la commission est calculée et affichée, jamais versée (CPY-06).

## S3 — Activer une copie et répliquer un ordre du fournisseur

CPY-02, CPY-03, CPY-05, DEV-CPY-01, DEV-CPY-02.

```mermaid
sequenceDiagram
  autonumber
  actor T as Trader copieur
  actor F as Fournisseur
  participant Web as Application web
  participant API as Passerelle API
  participant Svc as Service Copy
  participant S as copie : CopySubscription
  participant M as mandat : CopyMandate «complet»
  participant CM as commission : Commission «complet»
  participant CC as compteCopieur : TradingAccount
  participant GW as «interface» Mt5Gateway
  participant MT5 as Serveur MT5
  participant RS as Redis Streams
  participant DB as PostgreSQL

  Note over T,DB: Activation de la copie (CPY-02)
  T->>Web: choisir le fournisseur, le mode, la perte maximale
  Web->>API: POST /api/v1/copy-subscriptions (Bearer)
  API->>API: vérifier le jeton et le rôle trader
  API->>Svc: créer la copie
  Svc->>S: «create» (statut Configurée)
  Svc->>S: activer()
  rect rgb(255, 255, 255)
    S->>M: estValide()
    M-->>S: mandat signé et adéquation vérifiée (compte réel)
  end
  S-->>Svc: statut Active
  Svc->>DB: enregistrer la copie
  Svc-->>API: 201 Created
  API-->>Web: 201 Created
  Web-->>T: copie active

  Note over T,DB: Réplication (CPY-03, DEV-CPY-01)
  F->>MT5: ouvrir, modifier ou fermer une position
  MT5-->>GW: événement sur le compte du fournisseur
  GW-)RS: publier deal.opened
  RS-)Svc: deal.opened
  loop pour chaque copie active de ce fournisseur
    Svc->>S: repliquer(deal)
    S->>S: calculer le volume (mode, capital, perte max)
    break perte maximale atteinte
      S->>S: arreterParSysteme("perte max")
      Svc-->>Web: notification (WebSocket et e-mail)
    end
    S->>CC: passerOrdre(ordre copié)
    CC->>GW: envoyerOrdre(login, ordre, cléIdempotence)
    GW->>MT5: requête de trade
    alt ordre accepté
      MT5-->>GW: ticket de la position copiée
      GW-->>CC: ResultatOrdre (exécuté)
      CC-->>S: deal copié
    else ordre refusé (marge insuffisante, marché fermé)
      MT5-->>GW: code de refus
      GW-->>CC: ResultatOrdre (refusé)
      CC-->>S: refus, la copie continue (DEV-CPY-02)
    end
    S-->>Svc: exécution : CopyExecution (ticket source, ticket copié, volume, latence, statut)
    Svc->>DB: enregistrer dans copy_executions
    Svc-->>Web: canal copy:{subscriptionId} (WebSocket)
  end

  opt le copieur arrête sa copie (CPY-05)
    T->>Web: arrêter, avec ou sans clôture des positions
    Web->>API: DELETE /api/v1/copy-subscriptions/{id}?closePositions=
    API->>Svc: arrêter
    Svc->>S: arreter(cloturer)
    S-->>Svc: statut Arrêtée
    Svc-->>API: 200 OK
  end

  rect rgb(255, 255, 255)
    Note over Svc,CM: «complet» Chaque mois (CPY-04)
    Svc->>CM: calculer()
    CM-->>Svc: commission due au-dessus du plus haut historique
  end
```

## S4 — Bot : signal, ordre et arrêt sur perte maximale

BOT-01 à BOT-04, DEV-BOT-01.

```mermaid
sequenceDiagram
  autonumber
  actor T as Trader
  participant Web as Application web
  participant API as Passerelle API
  participant Svc as Service Bots
  participant B as bot : BotInstance
  participant C as compte : TradingAccount
  participant GW as «interface» Mt5Gateway
  participant MT5 as Serveur MT5
  participant DB as PostgreSQL

  Note over T,DB: Activation (BOT-02, BOT-04)
  T->>Web: choisir un bot, régler symbole, lot, SL/TP, perte max journalière
  Web->>API: POST /api/v1/bot-instances puis /start (Bearer)
  API->>Svc: activer le bot sur le compte
  Svc->>B: «create» (statut Configurée)
  Svc->>B: demarrer()
  B-->>Svc: statut Active
  Svc->>DB: enregistrer le bot
  Svc-->>API: 201 Created
  API-->>Web: 201 Created
  Web-->>T: bot actif

  Note over T,DB: Exécution (BOT-03)
  loop tant que le bot est Active
    MT5-->>GW: nouveau prix
    GW-)Svc: prix (Redis Streams)
    Svc->>B: calculerSignal(prix)
    B-->>Svc: signal (achat, vente ou rien)
    opt un signal est émis
      break perte maximale journalière atteinte (BOT-02)
        B->>B: arreterParSysteme("perte max journalière")
        Svc-->>Web: notification (WebSocket et e-mail)
      end
      B->>C: passerOrdre(ordre du bot)
      C->>GW: envoyerOrdre(login, ordre, cléIdempotence)
      GW->>MT5: requête de trade
      MT5-->>GW: exécuté ou refusé
      GW-->>C: ResultatOrdre
      C-->>B: deal ou refus
      B->>B: journaliser(signal, ordre, résultat)
      Svc->>DB: enregistrer dans bot_logs
      Svc-->>Web: canal bot:{instanceId} (WebSocket)
    end
  end

  opt le trader arrête son bot (BOT-04)
    T->>Web: arrêter le bot
    Web->>API: POST /api/v1/bot-instances/{id}/stop
    API->>Svc: arrêter
    Svc->>B: arreter()
    B-->>Svc: statut Arrêtée
    Svc-->>API: 200 OK
  end

  Note over Svc,B: Plantage du bot : statut En redémarrage et relance automatique. Après 3 plantages en 10 min : arreterParSysteme() et notification (DEV-BOT-01)
```
