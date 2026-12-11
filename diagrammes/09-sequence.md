# Diagrammes de séquence S3 et S4 — Copy trading et bot de trading

Scénarios S3 et S4 du cahier des charges de développement. Version fusionnée : structure reliée au diagramme de classes, avec les ajouts de Lucas Molendi (contrôles 401/403 et 422 à l'activation, contrôle de risque avant chaque ordre, clôture des positions à l'arrêt automatique, redémarrage du bot, enregistrement des opérations et des instantanés, commission mensuelle).

- Les messages envoyés aux objets sont les méthodes du [diagramme de classes](10-classes.md) : `activer`, `repliquer`, `arreter`, `arreterParSysteme` de `CopySubscription` ; `demarrer`, `calculerSignal`, `journaliser`, `arreter`, `arreterParSysteme` de `BotInstance` ; `passerOrdre`, `cloturerPosition` de `TradingAccount` ; `envoyer` de `Notification` ; `envoyerOrdre`, `cloturerPosition` de `Mt5Gateway` ; «complet» `estValide` de `CopyMandate`, `verifier` de `RiskLimit`, `calculer` de `Commission`.
- Le copy trading et les bots n'exécutent rien eux-mêmes : ils passent des ordres sur le compte, qui les envoie au pont avec les mêmes contrôles qu'un client (BOT-03, DEV-TRD-01). Chaque ordre porte une clé d'idempotence (DEV-TRD-02).
- Blanc «complet» : KYC, adéquation et mandat (CPY-07), contrôle de risque (DEV-RSK-01) et commission versée chaque mois (CPY-04). En V1 démo, la commission est calculée et affichée, jamais versée (CPY-06).
- Les états sont ceux du [diagramme d'états-transitions](08-etats-transitions.md) ; leur valeur dans l'API est entre parenthèses (`configured`, `active`, `restarting`, `stopped_by_system`, `stopped`).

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
  participant RL as limite : RiskLimit «complet»
  participant CM as commission : Commission «complet»
  participant CC as compteCopieur : TradingAccount
  participant N as notification : Notification
  participant GW as «interface» Mt5Gateway
  participant MT5 as Serveur MT5
  participant RS as Redis Streams
  participant DB as PostgreSQL

  Note over T,DB: Activation de la copie (CPY-02)
  T->>Web: choisir le fournisseur, le mode, SL/TP en %, la perte maximale
  Web->>API: POST /api/v1/copy-subscriptions (Bearer)
  API->>API: vérifier le jeton et le rôle
  alt jeton invalide ou rôle non autorisé
    API-->>Web: 401 ou 403
    Web-->>T: accès refusé
  else jeton et rôle valides
    API->>Svc: créer la copie
    Svc->>S: «create» (Configurée)
    Svc->>S: activer()
    rect rgb(255, 255, 255)
      S->>M: estValide()
      M-->>S: KYC, adéquation et mandat vérifiés (compte réel)
    end
    alt paramètres ou dossier non conformes
      S-->>Svc: refus et motif
      Svc-->>API: 422
      API-->>Web: 422 (application/problem+json)
      Web-->>T: corriger les paramètres
    else conformes
      S-->>Svc: Active (active)
      Svc->>DB: enregistrer la copie
      Svc-->>API: 201 Created
      API-->>Web: 201 Created
      Web-->>T: copie active
    end
  end

  Note over T,DB: Réplication (CPY-03, DEV-CPY-01)
  F->>MT5: ouvrir, modifier ou fermer une position
  MT5-->>GW: événement sur le compte du fournisseur
  GW-)RS: publier deal.opened
  RS-)Svc: deal.opened
  loop pour chaque copie active de ce fournisseur
    Svc->>S: repliquer(deal)
    S->>S: calculer le volume (mode, capital, SL/TP, perte max)
    rect rgb(255, 255, 255)
      S->>RL: verifier(ordre)
      RL-->>S: autorisé ou bloqué (DEV-RSK-01)
    end
    break perte maximale atteinte ou compte bloqué
      S->>S: arreterParSysteme(motif)
      opt clôturer les positions copiées
        S->>CC: cloturerPosition(ticket, volume)
        CC->>GW: cloturerPosition(login, ticket, volume)
        GW->>MT5: clôture
      end
      Svc->>N: envoyer()
      N-->>Web: notification (WebSocket et e-mail)
      Web-->>T: copie arrêtée par le système (stopped_by_system)
    end
    S->>CC: passerOrdre(ordre copié, cléIdempotence)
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
    S-->>Svc: CopyExecution (ticket source, ticket copié, volume, latence, statut, clé)
    Svc->>DB: enregistrer Deal, CopyExecution et AccountSnapshot
    Svc-->>Web: canal copy:{subscriptionId} (WebSocket)
    Web-->>T: position, P&L ou refus
  end

  opt le copieur arrête sa copie (CPY-05)
    T->>Web: arrêter, avec ou sans clôture des positions
    Web->>API: DELETE /api/v1/copy-subscriptions/{id}?closePositions=
    API->>Svc: arrêter
    Svc->>S: arreter(cloturer)
    S-->>Svc: Arrêtée (stopped)
    Svc-->>API: 200 OK
  end

  rect rgb(255, 255, 255)
    Note over Svc,DB: «complet» Clôture mensuelle des commissions (CPY-04)
    Svc->>DB: lire AccountStats et la dernière commission (high-water mark)
    Svc->>CM: calculer()
    CM-->>Svc: commission due au-dessus du plus haut déjà commissionné
    Svc->>DB: enregistrer la Commission et la Transaction qui la verse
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
  participant RL as limite : RiskLimit «complet»
  participant C as compte : TradingAccount
  participant N as notification : Notification
  participant GW as «interface» Mt5Gateway
  participant MT5 as Serveur MT5
  participant DB as PostgreSQL

  Note over T,DB: Activation (BOT-02, BOT-04)
  T->>Web: choisir un bot, régler symbole, lot, SL/TP, perte max journalière
  Web->>API: POST /api/v1/bot-instances puis /start (Bearer)
  API->>API: vérifier le jeton et le rôle
  alt jeton invalide ou rôle non autorisé
    API-->>Web: 401 ou 403
    Web-->>T: accès refusé
  else jeton et rôle valides
    API->>Svc: activer le bot sur le compte
    Svc->>B: «create» (Configurée)
    alt paramètres hors du schéma du bot
      Svc-->>API: 422
      API-->>Web: 422 (application/problem+json)
      Web-->>T: corriger les paramètres
    else paramètres valides
      Svc->>B: demarrer()
      B-->>Svc: Active (active)
      Svc->>DB: enregistrer le bot, compte piloté par un bot
      Svc-->>API: 201 Created
      API-->>Web: 201 Created
      Web-->>T: bot actif
    end
  end

  Note over T,DB: Exécution (BOT-03)
  loop tant que le bot est actif
    MT5-->>GW: nouveau prix (PriceBar)
    GW-)Svc: prix (Redis Streams)
    Svc->>B: calculerSignal(prix)
    B-->>Svc: signal (achat, vente ou rien)
    opt un signal est émis
      rect rgb(255, 255, 255)
        B->>RL: verifier(ordre)
        RL-->>B: autorisé ou bloqué (DEV-RSK-01)
      end
      break perte maximale journalière atteinte (BOT-02) ou compte bloqué
        B->>B: arreterParSysteme(motif)
        Svc->>N: envoyer()
        N-->>Web: notification (WebSocket et e-mail)
        Web-->>T: bot arrêté par le système (stopped_by_system)
      end
      B->>C: passerOrdre(ordre du bot, cléIdempotence)
      C->>GW: envoyerOrdre(login, ordre, cléIdempotence)
      GW->>MT5: requête de trade
      MT5-->>GW: exécuté ou refusé
      GW-->>C: ResultatOrdre
      C-->>B: deal ou refus
      B->>B: journaliser(signal, ordre, résultat)
      Svc->>DB: enregistrer Deal, BotLog et AccountSnapshot
      Svc-->>Web: canal bot:{instanceId} (WebSocket)
    end
  end

  opt plantage du bot (DEV-BOT-01)
    Svc->>B: relancer (En redémarrage, restarting, redémarrages + 1)
    alt relance réussie
      B-->>Svc: Active (active)
    else 3 plantages en 10 minutes
      Svc->>B: arreterParSysteme("plantages répétés")
      Svc->>N: envoyer()
    end
  end

  opt le trader arrête son bot (BOT-04)
    T->>Web: arrêter le bot
    Web->>API: POST /api/v1/bot-instances/{id}/stop
    API->>Svc: arrêter
    Svc->>B: arreter()
    B-->>Svc: Arrêtée (stopped)
    Svc-->>API: 200 OK
  end
```
