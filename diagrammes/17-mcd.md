# MCD — Plateforme de trading (Merise, produit complet)

Modèle conceptuel tiré du [MLD](11-mld.md) : il montre les entités, leurs propriétés principales et les associations, sans les clés étrangères, qui n'apparaissent qu'au passage au MLD. Noms en anglais, comme le MLD, le diagramme de classes et l'OpenAPI.

- Traits pleins : V1 démo. Pointillés : produit complet.
- Mermaid ne dessine pas les ovales des associations Merise : le nom de l'association est écrit sur le lien, et le tableau sous le diagramme donne les cardinalités Merise (min,max), lues depuis l'entité.

```mermaid
erDiagram
  USER {
    uuid id PK
    string email
    string status
  }
  TRADING_ACCOUNT {
    uuid id PK
    int mt5_login
    string name
    string type
    string mt5_group
    decimal initial_balance
    string status
  }
  DEAL {
    uuid id PK
    int mt5_ticket
    string symbol
    string side
    decimal volume
    decimal profit
    string source
  }
  ACCOUNT_SNAPSHOT {
    uuid id PK
    datetime taken_at
    decimal balance
    decimal equity
    decimal margin
  }
  ACCOUNT_STATS {
    uuid id PK
    string period
    decimal return_percent
    decimal win_rate
    decimal profit_factor
    decimal max_drawdown
  }
  PRICE_BAR {
    int id PK
    string symbol
    string timeframe
    datetime start_at
    decimal open
    decimal close
  }
  PROVIDER_PROFILE {
    uuid id PK
    string description
    date active_since
    boolean visible
  }
  COPY_SUBSCRIPTION {
    uuid id PK
    string mode
    decimal ratio
    decimal stop_loss_pct
    decimal max_loss
    string status
  }
  COPY_EXECUTION {
    uuid id PK
    int source_ticket
    int copy_ticket
    int latency_ms
    string status
  }
  BOT {
    uuid id PK
    string name
    string version
    json parameter_schema
  }
  BOT_INSTANCE {
    uuid id PK
    json parameters
    decimal max_daily_loss
    string status
  }
  BOT_LOG {
    uuid id PK
    datetime logged_at
    string signal
    string result
  }
  NOTIFICATION {
    uuid id PK
    string type
    string channel
    boolean read
  }
  AUDIT_LOG {
    uuid id PK
    string action
    string target_type
    datetime logged_at
  }
  KYC_VERIFICATION {
    uuid id PK
    string status
    boolean sanctions_pep
  }
  SUITABILITY_ANSWER {
    uuid id PK
    int score
  }
  PAYMENT_METHOD {
    uuid id PK
    string type
    string holder
    boolean verified
  }
  TRANSACTION {
    uuid id PK
    string type
    decimal amount
    string status
  }
  COPY_MANDATE {
    uuid id PK
    string version
    datetime signed_at
    datetime revoked_at
  }
  COMMISSION {
    uuid id PK
    string period
    decimal high_water_mark
    decimal amount
  }
  RISK_LIMIT {
    uuid id PK
    decimal max_exposure
    boolean blocked
  }

  USER ||--o{ TRADING_ACCOUNT : owns
  USER ||--o{ NOTIFICATION : receives
  USER |o--o{ AUDIT_LOG : performs
  TRADING_ACCOUNT ||--o{ DEAL : records
  TRADING_ACCOUNT ||--o{ ACCOUNT_SNAPSHOT : captures
  TRADING_ACCOUNT ||--o{ ACCOUNT_STATS : measures
  TRADING_ACCOUNT ||--o| PROVIDER_PROFILE : publishes
  TRADING_ACCOUNT ||--o{ COPY_SUBSCRIPTION : is_copied
  TRADING_ACCOUNT ||--o{ COPY_SUBSCRIPTION : follows
  COPY_SUBSCRIPTION ||--o{ COPY_EXECUTION : produces
  COPY_SUBSCRIPTION |o--o{ NOTIFICATION : concerns
  BOT ||--o{ BOT_INSTANCE : instantiates
  TRADING_ACCOUNT ||--o{ BOT_INSTANCE : drives
  BOT_INSTANCE ||--o{ BOT_LOG : logs
  BOT_INSTANCE |o--o{ NOTIFICATION : concerns
  USER ||..o{ KYC_VERIFICATION : verifies
  USER ||..o{ SUITABILITY_ANSWER : answers
  USER ||..o{ PAYMENT_METHOD : registers
  TRADING_ACCOUNT ||..o{ TRANSACTION : moves
  PAYMENT_METHOD ||..o{ TRANSACTION : is_used_by
  USER |o..o{ TRANSACTION : approves
  COPY_SUBSCRIPTION ||..o{ COPY_MANDATE : frames
  USER ||..o{ COPY_MANDATE : signs
  COPY_SUBSCRIPTION ||..o{ COMMISSION : generates
  TRANSACTION |o..o| COMMISSION : pays
  TRADING_ACCOUNT ||..o| RISK_LIMIT : limits
```

## Associations et cardinalités Merise

| Association | Entité A (card.) | Entité B (card.) | Lecture |
| --- | --- | --- | --- |
| owns | USER (0,n) | TRADING_ACCOUNT (1,1) | Un utilisateur a de 0 à 5 comptes démo ; un compte a un seul propriétaire |
| receives | USER (0,n) | NOTIFICATION (1,1) |  |
| performs | USER (0,n) | AUDIT_LOG (0,1) | 0 si l'auteur a supprimé son compte (RGPD) |
| records | TRADING_ACCOUNT (0,n) | DEAL (1,1) |  |
| captures | TRADING_ACCOUNT (0,n) | ACCOUNT_SNAPSHOT (1,1) | Un instantané par minute |
| measures | TRADING_ACCOUNT (0,n) | ACCOUNT_STATS (1,1) | Une ligne par période |
| publishes | TRADING_ACCOUNT (0,1) | PROVIDER_PROFILE (1,1) |  |
| is_copied | TRADING_ACCOUNT (0,n) | COPY_SUBSCRIPTION (1,1) | Compte du fournisseur |
| follows | TRADING_ACCOUNT (0,n) | COPY_SUBSCRIPTION (1,1) | Compte du copieur |
| produces | COPY_SUBSCRIPTION (0,n) | COPY_EXECUTION (1,1) |  |
| concerns | COPY_SUBSCRIPTION (0,n) | NOTIFICATION (0,1) |  |
| instantiates | BOT (0,n) | BOT_INSTANCE (1,1) |  |
| drives | TRADING_ACCOUNT (0,n) | BOT_INSTANCE (1,1) |  |
| logs | BOT_INSTANCE (0,n) | BOT_LOG (1,1) |  |
| concerns | BOT_INSTANCE (0,n) | NOTIFICATION (0,1) |  |
| verifies | USER (0,n) | KYC_VERIFICATION (1,1) | «complet» |
| answers | USER (0,n) | SUITABILITY_ANSWER (1,1) | «complet» |
| registers | USER (0,n) | PAYMENT_METHOD (1,1) | «complet» |
| moves | TRADING_ACCOUNT (0,n) | TRANSACTION (1,1) | «complet» |
| is_used_by | PAYMENT_METHOD (0,n) | TRANSACTION (1,1) | «complet» |
| approves | USER (0,n) | TRANSACTION (0,2) | «complet» Deux responsables différents par retrait validé |
| frames | COPY_SUBSCRIPTION (0,n) | COPY_MANDATE (1,1) | «complet» Historique des mandats ; un seul actif (non révoqué) |
| signs | USER (0,n) | COPY_MANDATE (1,1) | «complet» |
| generates | COPY_SUBSCRIPTION (0,n) | COMMISSION (1,1) | «complet» Une commission par mois |
| pays | TRANSACTION (0,1) | COMMISSION (0,1) | «complet» Transaction qui verse la commission |
| limits | TRADING_ACCOUNT (0,1) | RISK_LIMIT (1,1) | «complet» |

PRICE_BAR n'a aucune association : les prix sont communs à tous les utilisateurs.

Passage au MLD : chaque association (0,n)–(1,1) devient une clé étrangère dans la table côté (1,1) ; les associations (0,1)–(1,1) donnent une clé étrangère unique (`provider_profiles.account_id`, `risk_limits.account_id`). `approves` devient deux clés étrangères dans `transactions` (`first_approver_id`, `second_approver_id`). `frames` reste en (0,n) : `copy_mandates.subscription_id` n'est pas unique, un index partiel limite à un mandat non révoqué par copie.
