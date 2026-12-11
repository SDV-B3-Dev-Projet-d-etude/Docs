# Diagramme de séquence S6 — Dépôt et retrait (produit complet)

Scénario S6 du cahier des charges de développement : CPT-04, DEV-PAY-01, DEV-PAY-02. **Tout ce scénario relève du produit complet** : la V1 démo n'a ni dépôt ni retrait.

- Les messages envoyés aux objets sont les méthodes du [diagramme de classes](10-classes.md) : `deposer` et `demanderRetrait` de `TradingAccount`, `verifier` de `PaymentMethod`, `confirmer` et `valider` de `Transaction`, `crediter`, `debiter` et `lireCompte` de `Mt5Gateway`, `tracer` de `AuditLog`.
- Aucune donnée de carte n'est stockée chez nous : seul le jeton du prestataire l'est. Les webhooks sont signés et idempotents (DEV-PAY-01).

```mermaid
sequenceDiagram
  autonumber
  actor T as Trader
  actor CO as Conformité
  participant Web as Application web
  participant KC as Keycloak
  participant SCP as Service Conformité et paiements
  participant C as compte : TradingAccount
  participant M as moyen : PaymentMethod
  participant TX as transaction : Transaction
  participant PSP as Prestataire de paiement
  participant GW as «interface» Mt5Gateway
  participant AL as AuditLog

  Note over T,AL: Dépôt par carte ou SEPA (CPT-04, DEV-PAY-01)
  T->>Web: déposer un montant
  Web->>SCP: POST /api/v1/accounts/{id}/deposits (via la passerelle, Idempotency-Key)
  SCP->>C: deposer(montant, moyen)
  C->>TX: «create» (type DEPOT, statut EN_ATTENTE)
  C-->>SCP: transaction
  SCP->>PSP: créer une session de paiement (référence de la transaction)
  PSP-->>Web: page de paiement du prestataire
  T->>PSP: saisir la carte et valider (3-D Secure)
  PSP->>SCP: webhook paiement réussi (signé)
  SCP->>SCP: vérifier la signature et que le webhook n'a pas déjà été traité
  SCP->>TX: confirmer(webhook)
  SCP->>GW: crediter(login, montant)
  GW-->>SCP: solde crédité
  SCP->>AL: tracer(trader, "dépôt", compte, montant)
  SCP-->>Web: notification « dépôt crédité »

  Note over T,AL: Retrait (CPT-04, DEV-PAY-02)
  T->>Web: demander un retrait
  Web->>KC: re-authentification TOTP
  KC-->>Web: jeton récent
  Web->>SCP: POST /api/v1/accounts/{id}/withdrawals (via la passerelle)
  SCP->>M: verifier(titulaire)
  break le moyen de paiement n'est pas au nom du client
    M-->>SCP: refus
    SCP-->>Web: 422 retrait refusé
  end
  SCP->>C: demanderRetrait(montant, moyen)
  C->>GW: lireCompte(login)
  GW-->>C: marge libre suffisante
  C->>TX: «create» (type RETRAIT, statut EN_ATTENTE)
  C-->>SCP: transaction
  opt montant au-delà du seuil (DEV-PAY-02)
    CO->>TX: valider(responsable 1)
    CO->>TX: valider(responsable 2)
  end
  SCP->>GW: debiter(login, montant)
  GW-->>SCP: solde débité
  SCP->>PSP: virement vers le moyen du client
  PSP->>SCP: webhook virement envoyé (signé)
  SCP->>TX: confirmer(webhook)
  SCP->>AL: tracer(trader, "retrait", compte, montant)
  SCP-->>Web: notification « retrait envoyé »
```
