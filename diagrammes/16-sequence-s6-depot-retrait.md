# Diagramme de séquence S6 — Dépôt et retrait (produit complet)

Scénario S6 du cahier des charges de développement : CPT-04, DEV-PAY-01, DEV-PAY-02. **Tout ce scénario relève du produit complet** : la V1 démo n'a ni dépôt ni retrait.

- Les messages envoyés aux objets sont les méthodes du [diagramme de classes](10-classes.md) : `deposit` et `requestWithdrawal` de `TradingAccount`, `verify` de `PaymentMethod`, `confirm` et `approve` de `Transaction`, `credit`, `debit` et `readAccount` de `Mt5Gateway`, `record` de `AuditLog`.
- **Double validation d'un retrait** au-delà du seuil (DEV-PAY-02) : `Transaction.approve(approver)` est appelée deux fois, par deux responsables différents ; le premier appel passe le statut à `TO_APPROVE`, le second à `APPROVED`. Le même responsable ne peut pas valider deux fois (contrôle aussi en base).
- Les routes `POST /api/v1/accounts/{id}/deposits` et `POST /api/v1/accounts/{id}/withdrawals` appartiennent au produit complet : elles ne sont pas dans l'OpenAPI de la V1 et y seront ajoutées avec le service Conformité et paiements.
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
  SCP->>C: deposit(amount, method)
  C->>TX: «create» (type DEPOSIT, status PENDING)
  C-->>SCP: transaction
  SCP->>PSP: créer une session de paiement (référence de la transaction)
  PSP-->>Web: page de paiement du prestataire
  T->>PSP: saisir la carte et valider (3-D Secure)
  PSP->>SCP: webhook paiement réussi (signé)
  SCP->>SCP: vérifier la signature et que le webhook n'a pas déjà été traité
  SCP->>TX: confirm(webhook)
  SCP->>GW: credit(login, amount)
  GW-->>SCP: solde crédité
  SCP->>AL: record(trader, "dépôt", account, amount)
  SCP-->>Web: notification « dépôt crédité »

  Note over T,AL: Retrait (CPT-04, DEV-PAY-02)
  T->>Web: demander un retrait
  Web->>KC: re-authentification TOTP
  KC-->>Web: jeton récent
  Web->>SCP: POST /api/v1/accounts/{id}/withdrawals (via la passerelle)
  SCP->>M: verify(holder)
  break le moyen de paiement n'est pas au nom du client
    M-->>SCP: refus
    SCP-->>Web: 422 retrait refusé
  end
  SCP->>C: requestWithdrawal(amount, method)
  C->>GW: readAccount(login)
  GW-->>C: marge libre suffisante
  C->>TX: «create» (type WITHDRAWAL, status PENDING)
  C-->>SCP: transaction
  opt montant au-delà du seuil (DEV-PAY-02)
    CO->>TX: approve(approver 1)
    TX-->>CO: status TO_APPROVE (firstApproverId)
    CO->>TX: approve(approver 2)
    break approver 2 identique à approver 1
      TX-->>CO: refus : deux responsables différents sont requis
    end
    TX-->>CO: status APPROVED (secondApproverId)
  end
  SCP->>GW: debit(login, amount)
  GW-->>SCP: solde débité
  SCP->>PSP: virement vers le moyen du client
  PSP->>SCP: webhook virement envoyé (signé)
  SCP->>TX: confirm(webhook)
  SCP->>AL: record(trader, "retrait", account, amount)
  SCP-->>Web: notification « retrait envoyé »
```
