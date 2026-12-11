# Diagramme de séquence S5 — Suspension par un administrateur

Scénario S5 du cahier des charges de développement : DEV-BO-01, BO-01, NOT-01.

- Les messages envoyés aux objets sont les méthodes du [diagramme de classes](10-classes.md) : `suspend` et `liftSuspension` de `User` et de `TradingAccount`, `stopBySystem` de `CopySubscription` et de `BotInstance`, `record` de `AuditLog`, `send` de `Notification`, `disableTrading` et `enableTrading` de `Mt5Gateway`.
- Une copie ou un bot suspendu passe à l'état « Arrêtée par le système » ([diagramme d'états-transitions](08-etats-transitions.md)).
- Blanc «complet» : validation par un deuxième responsable pour un compte réel, produit complet uniquement.
- Routes (fichier OpenAPI) : `PUT /admin/users/{userId}/suspension`, `PUT /admin/copy-subscriptions/{subscriptionId}/suspension`, `PUT /admin/bot-instances/{botInstanceId}/suspension` ; la levée par `DELETE` sur la même route. Les trois routes sont dans l'OpenAPI 1.1.1 (DEV-BO-01).

```mermaid
sequenceDiagram
  autonumber
  actor A as Administrateur
  participant BO as Back-office
  participant API as Passerelle API
  participant Svc as Service concerné
  participant U as utilisateur : User
  participant C as compte : TradingAccount
  participant S as copie : CopySubscription
  participant B as bot : BotInstance
  participant GW as «interface» Mt5Gateway
  participant AL as AuditLog
  participant N as notification : Notification

  A->>BO: rechercher l'utilisateur, la copie ou le bot
  BO->>API: GET /api/v1/admin/users?q= (Bearer)
  API->>API: vérifier le jeton et le rôle admin
  API-->>BO: fiche utilisateur : comptes, copies, bots, audit (BO-01)
  A->>BO: cliquer sur « Suspendre », saisir le motif
  BO->>API: PUT /api/v1/admin/{cible}/{id}/suspension (motif, clôturer ?)
  API->>Svc: suspension (cible, motif)
  rect rgb(255, 255, 255)
    Note over A,Svc: «complet» Compte réel : un deuxième responsable valide avant l'exécution
  end

  alt suspendre un utilisateur
    Svc->>U: suspend(reason)
    loop pour chaque compte de l'utilisateur
      U->>C: suspend(reason)
      C->>GW: disableTrading(login)
      opt l'administrateur choisit de clôturer les positions
        C->>GW: closePosition(login, ticket, volume)
      end
    end
    loop pour chaque copie et chaque bot de ses comptes
      Svc->>S: stopBySystem(reason)
      Svc->>B: stopBySystem(reason)
    end
  else suspendre une copie
    Svc->>S: stopBySystem(reason)
    opt clôturer les positions copiées
      S->>C: closePosition(ticket, volume)
      C->>GW: closePosition(login, ticket, volume)
    end
  else suspendre un bot
    Svc->>B: stopBySystem(reason)
  end

  Svc->>AL: record(admin, "suspension", target, reason)
  Svc->>N: send() au trader, e-mail et in-app (NOT-01)
  Svc-->>API: 200 OK
  API-->>BO: 200 OK
  BO-->>A: statut « Suspendu » ou « Arrêtée par le système »

  opt l'administrateur lève la suspension d'un utilisateur
    A->>BO: cliquer sur « Lever la suspension »
    BO->>API: DELETE /api/v1/admin/users/{userId}/suspension
    API->>Svc: levée
    Svc->>U: liftSuspension()
    loop pour chaque compte de l'utilisateur
      U->>C: liftSuspension()
      C->>GW: enableTrading(login)
    end
    Svc->>AL: record(admin, "levée de suspension", target, reason)
    Svc-->>API: 200 OK
  end
```

Les copies et les bots arrêtés par la suspension ne redémarrent pas seuls à la levée : le trader les relance lui-même (transition « relancer » vers Configurée).
