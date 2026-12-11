# MLD — Plateforme de trading (produit complet)

21 tables, générées depuis le [script SQL](../annexes/schema.sql), qui fait foi ; le détail de chaque colonne est dans le [dictionnaire de données](../annexes/dictionnaire-de-donnees.md).

- **Nommage** : anglais et `snake_case`, comme l'OpenAPI et le [diagramme de classes](10-classes.md). **Types** : ceux de PostgreSQL, comme le prévoit le DTAC (`numeric` pour les montants, `timestamptz` pour les dates).
- Les liens en pointillés concernent les tables du produit complet : `kyc_verifications`, `suitability_answers`, `payment_methods`, `transactions`, `copy_mandates`, `commissions`, `risk_limits`. La table `price_bars` n'a pas de lien : les bougies sont communes à tous les utilisateurs.
- `copy_mandates` garde l'historique des mandats d'une copie ; un index unique partiel n'autorise qu'un mandat non révoqué à la fois. `transactions` enregistre les deux responsables d'un retrait validé (`first_approver_id`, `second_approver_id`), qui doivent être différents.

```mermaid
erDiagram
  users {
    uuid id PK
    varchar keycloak_id "unique"
    varchar email "unique"
    varchar status
    varchar kyc_status
    timestamptz created_at
  }
  trading_accounts {
    uuid id PK
    bigint mt5_login "unique"
    varchar name
    varchar type
    varchar mt5_group
    char currency
    numeric initial_balance
    varchar role
    boolean bot_driven
    varchar status
    uuid user_id FK
  }
  deals {
    uuid id PK
    bigint mt5_ticket
    varchar symbol
    varchar side
    numeric volume
    numeric profit
    varchar source
    timestamptz opened_at
    timestamptz closed_at
    varchar idempotency_key "unique"
    uuid account_id FK
  }
  account_snapshots {
    uuid id PK
    timestamptz taken_at PK
    numeric balance
    numeric equity
    numeric margin
    numeric free_margin
    uuid account_id FK
  }
  account_stats {
    uuid id PK
    varchar period
    numeric return_percent
    numeric win_rate
    numeric profit_factor
    numeric max_drawdown
    uuid account_id FK
  }
  price_bars {
    bigserial id PK
    varchar symbol
    varchar timeframe
    timestamptz start_at PK
    numeric open
    numeric high
    numeric low
    numeric close
    numeric volume
  }
  provider_profiles {
    uuid id PK
    text description
    date active_since
    int followers
    boolean visible
    uuid account_id FK "unique"
  }
  copy_subscriptions {
    uuid id PK
    varchar mode
    numeric ratio
    numeric fixed_lot
    numeric stop_loss_pct
    numeric take_profit_pct
    numeric max_loss
    varchar status
    varchar stop_reason
    uuid source_account_id FK
    uuid follower_account_id FK
  }
  copy_executions {
    uuid id PK
    bigint source_ticket
    bigint copy_ticket
    numeric volume
    int latency_ms
    varchar status
    varchar reject_reason
    varchar idempotency_key "unique"
    uuid subscription_id FK
  }
  bots {
    uuid id PK
    varchar name
    text description
    varchar version
    jsonb parameter_schema
  }
  bot_instances {
    uuid id PK
    jsonb parameters
    numeric max_daily_loss
    varchar status
    int restarts
    varchar stop_reason
    uuid bot_id FK
    uuid account_id FK
  }
  bot_logs {
    uuid id PK
    timestamptz logged_at
    varchar level
    varchar signal
    jsonb order_data
    varchar result
    varchar idempotency_key
    uuid bot_instance_id FK
  }
  notifications {
    uuid id PK
    varchar type
    varchar channel
    text body
    boolean read
    timestamptz created_at
    uuid user_id FK
    uuid subscription_id FK
    uuid bot_instance_id FK
  }
  audit_log {
    uuid id PK
    varchar action
    varchar target_type
    varchar target_id
    jsonb before_data
    jsonb after_data
    varchar source_ip
    timestamptz logged_at
    uuid actor_id FK
  }
  kyc_verifications {
    uuid id PK
    varchar provider
    varchar status
    varchar risk_level
    boolean sanctions_pep
    timestamptz verified_at
    uuid user_id FK
  }
  suitability_answers {
    uuid id PK
    jsonb answers
    int score
    timestamptz answered_at
    uuid user_id FK
  }
  payment_methods {
    uuid id PK
    varchar type
    varchar holder
    char last4
    varchar provider_token
    boolean verified
    uuid user_id FK
  }
  transactions {
    uuid id PK
    varchar type
    numeric amount
    char currency
    varchar status
    varchar provider_ref "unique"
    timestamptz created_at
    uuid first_approver_id FK
    uuid second_approver_id FK
    uuid account_id FK
    uuid payment_method_id FK
  }
  copy_mandates {
    uuid id PK
    varchar version
    timestamptz signed_at
    varchar signature_proof
    timestamptz revoked_at
    uuid subscription_id FK
    uuid user_id FK
  }
  commissions {
    uuid id PK
    varchar period
    numeric high_water_mark
    numeric rate
    numeric amount
    varchar status
    uuid subscription_id FK
    uuid transaction_id FK "unique"
  }
  risk_limits {
    uuid id PK
    numeric max_exposure
    jsonb symbol_limits
    boolean blocked
    varchar reason
    uuid account_id FK "unique"
  }

  users ||--o{ trading_accounts : owns
  users ||--o{ notifications : receives
  users |o--o{ audit_log : acts
  trading_accounts ||--o{ deals : contains
  trading_accounts ||--o{ account_snapshots : contains
  trading_accounts ||--o{ account_stats : contains
  trading_accounts ||--o| provider_profiles : publishes
  trading_accounts ||--o{ copy_subscriptions : source
  trading_accounts ||--o{ copy_subscriptions : follower
  copy_subscriptions ||--o{ copy_executions : traces
  bots ||--o{ bot_instances : instantiates
  trading_accounts ||--o{ bot_instances : drives
  bot_instances ||--o{ bot_logs : logs
  copy_subscriptions |o--o{ notifications : about
  bot_instances |o--o{ notifications : about
  users ||..o{ kyc_verifications : verifies
  users ||..o{ suitability_answers : answers
  users ||..o{ payment_methods : registers
  trading_accounts ||..o{ transactions : moves
  payment_methods ||..o{ transactions : used_by
  users |o..o{ transactions : approves
  copy_subscriptions ||..o{ copy_mandates : history
  users ||..o{ copy_mandates : signs
  copy_subscriptions ||..o{ commissions : generates
  transactions |o..o| commissions : pays
  trading_accounts ||..o| risk_limits : limits
```
