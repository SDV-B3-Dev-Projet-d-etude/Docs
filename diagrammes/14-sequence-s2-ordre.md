# Diagramme de séquence S2 — Passer un ordre et suivre la position

Scénario S2 du cahier des charges de développement : TRD-01 à TRD-03, DEV-TRD-01, DEV-TRD-02, NOT-01.

- Les messages envoyés aux objets sont les méthodes du [diagramme de classes](10-classes.md) : `placeOrder`, `modifyPosition`, `closePosition` de `TradingAccount`, `check` de `RiskLimit`, `send` de `Notification`, `compute` de `AccountStats`, et celles de l'interface `Mt5Gateway`.
- `modifyPosition` renvoie un `OrderResult`, comme `placeOrder` : MT5 peut refuser un SL ou un TP. Elle n'a pas de clé d'idempotence, car appliquer deux fois les mêmes SL et TP donne le même résultat ; la clôture, elle, en a une.
- Toute exécution passe par le pont MT5 : aucun service n'écrit lui-même une position (DEV-TRD-01).
- Blanc «complet» : contrôle de risque avant envoi, produit complet uniquement (DEV-RSK-01).

```mermaid
sequenceDiagram
  autonumber
  actor T as Trader
  participant Web as Application web
  participant API as Passerelle API
  participant Svc as Service Trading
  participant DB as PostgreSQL
  participant C as compte : TradingAccount
  participant R as limites : RiskLimit «complet»
  participant GW as «interface» Mt5Gateway
  participant MT5 as Serveur MT5
  participant N as notification : Notification
  participant ST as stats : AccountStats

  T->>Web: remplir le ticket (symbole, sens, volume, SL, TP)
  Web->>API: POST /api/v1/accounts/{id}/orders (Bearer, Idempotency-Key)
  API->>API: vérifier le jeton, le rôle et la limite de 10 ordres par seconde
  API->>Svc: ordre
  Svc->>DB: le compte appartient-il au trader ?
  DB-->>Svc: oui, compte au statut active
  Svc->>C: placeOrder(order, idempotencyKey)
  rect rgb(255, 255, 255)
    C->>R: check(order)
    R-->>C: ordre autorisé
  end
  C->>GW: sendOrder(login, order, idempotencyKey)
  GW->>MT5: requête de trade
  alt ordre exécuté
    MT5-->>GW: ticket de la position
    GW-->>C: OrderResult (exécuté)
    C-->>Svc: deal : Deal
    Svc->>DB: enregistrer le deal
    Svc->>N: send() « ordre exécuté » (NOT-01)
    Svc-->>API: 201 Created
  else ordre refusé (marge insuffisante, marché fermé)
    MT5-->>GW: code de refus
    GW-->>C: OrderResult (refusé)
    C-->>Svc: INSUFFICIENT_MARGIN ou MARKET_CLOSED
    Svc-->>API: 422 (RFC 9457)
  end
  API-->>Web: réponse
  Web-->>T: position ouverte ou motif du refus

  loop à chaque tick, tant que la position est ouverte (TRD-03)
    MT5-->>GW: nouveau prix
    Svc->>GW: readAccount(login)
    GW-->>Svc: AccountState (marge, marge libre, niveau de marge, P&L)
    Svc-->>Web: canal account:{id} (WebSocket)
  end

  opt modifier le SL ou le TP (TRD-02)
    T->>Web: nouveau SL / TP
    Web->>API: PATCH /api/v1/accounts/{id}/positions/{positionId}
    API->>Svc: modification
    Svc->>C: modifyPosition(ticket, stopLoss, takeProfit)
    C->>GW: modifyPosition(login, ticket, stopLoss, takeProfit)
    GW->>MT5: requête de modification
    alt modification acceptée
      MT5-->>GW: acceptée
      GW-->>C: OrderResult (accepted)
      C-->>Svc: OrderResult
      Svc-->>API: 200 OK
      API-->>Web: 200 OK
    else SL ou TP refusé par MT5 (trop proche du prix, côté invalide)
      MT5-->>GW: code de refus
      GW-->>C: OrderResult (rejected)
      C-->>Svc: OrderResult
      Svc-->>API: 422 (application/problem+json)
      API-->>Web: 422, la position garde ses anciens SL et TP
    end
  end

  opt clôturer totalement ou partiellement (TRD-02)
    T->>Web: clôturer (volume)
    Web->>API: POST /api/v1/accounts/{id}/positions/{positionId}/close (Idempotency-Key)
    API->>Svc: clôture
    Svc->>C: closePosition(ticket, volume)
    C->>GW: closePosition(login, ticket, volume)
    GW->>MT5: requête de clôture
    MT5-->>GW: position clôturée
    GW-->>C: OrderResult
    C-->>Svc: deal de clôture : Deal
    Svc->>DB: enregistrer le deal
    Svc->>ST: compute() (DEV-ANA-01)
    Svc-->>API: 200 OK
    API-->>Web: 200 OK
    Web-->>T: position clôturée, P&L réalisé
  end
```
