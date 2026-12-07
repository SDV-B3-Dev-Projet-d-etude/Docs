# MLD — Plateforme de trading (produit complet)

21 tables. Les liens en pointillés concernent les tables du produit complet : `kyc_verifications`, `suitability_answers`, `payment_methods`, `transactions`, `copy_mandates`, `commissions`, `risk_limits`. La table `price_bars` n'a pas de lien : les bougies sont communes à tous les utilisateurs.

```mermaid
erDiagram
  users {
    uuid id PK
    varchar keycloak_id
    varchar email
    varchar statut
    varchar statut_kyc
    timestamp created_at
  }
  trading_accounts {
    uuid id PK
    bigint mt5_login
    varchar type
    varchar groupe
    char devise
    decimal solde_initial
    varchar role
    boolean pilote_par_bot
    uuid user_id FK
  }
  deals {
    uuid id PK
    bigint ticket
    varchar symbole
    varchar sens
    decimal volume
    decimal profit
    varchar origine
    timestamp ouvert_le
    timestamp ferme_le
    uuid account_id FK
  }
  account_snapshots {
    uuid id PK
    timestamp ts
    decimal solde
    decimal equite
    decimal marge
    decimal marge_libre
    uuid account_id FK
  }
  account_stats {
    uuid id PK
    varchar periode
    decimal rendement
    decimal taux_reussite
    decimal profit_factor
    decimal drawdown_max
    uuid account_id FK
  }
  price_bars {
    bigserial id PK
    varchar symbole
    varchar unite_temps
    timestamp ts
    decimal ouverture
    decimal haut
    decimal bas
    decimal cloture
    decimal volume
  }
  provider_profiles {
    uuid id PK
    text description
    date actif_depuis
    int nb_copieurs
    boolean visible
    uuid account_id FK "unique"
  }
  copy_subscriptions {
    uuid id PK
    varchar mode
    decimal valeur
    decimal perte_max
    varchar statut
    uuid source_account_id FK
    uuid copier_account_id FK
  }
  copy_executions {
    uuid id PK
    bigint ticket_source
    bigint ticket_copie
    decimal volume
    int latence_ms
    varchar statut
    varchar motif_refus
    uuid subscription_id FK
  }
  bots {
    uuid id PK
    varchar nom
    text description
    varchar version
    jsonb schema_parametres
  }
  bot_instances {
    uuid id PK
    jsonb parametres
    decimal perte_max_jour
    varchar statut
    int redemarrages
    uuid bot_id FK
    uuid account_id FK
  }
  bot_logs {
    uuid id PK
    timestamp ts
    varchar niveau
    varchar signal
    jsonb ordre
    varchar resultat
    uuid bot_instance_id FK
  }
  notifications {
    uuid id PK
    varchar type
    varchar canal
    text contenu
    boolean lu
    timestamp created_at
    uuid user_id FK
  }
  audit_log {
    uuid id PK
    varchar action
    varchar cible
    jsonb avant
    jsonb apres
    varchar ip
    timestamp ts
    uuid acteur_id FK
  }
  kyc_verifications {
    uuid id PK
    varchar prestataire
    varchar statut
    varchar niveau_risque
    boolean sanctions_ppe
    timestamp verifie_le
    uuid user_id FK
  }
  suitability_answers {
    uuid id PK
    jsonb reponses
    int score
    timestamp repondu_le
    uuid user_id FK
  }
  payment_methods {
    uuid id PK
    varchar type
    varchar titulaire
    char derniers4
    varchar jeton_prestataire
    boolean verifie
    uuid user_id FK
  }
  transactions {
    uuid id PK
    varchar type
    decimal montant
    char devise
    varchar statut
    varchar ref_prestataire
    timestamp created_at
    uuid account_id FK
    uuid payment_method_id FK
  }
  copy_mandates {
    uuid id PK
    varchar version
    timestamp signe_le
    varchar preuve_signature
    timestamp revoque_le
    uuid subscription_id FK "unique"
    uuid user_id FK
  }
  commissions {
    uuid id PK
    varchar periode
    decimal high_water_mark
    decimal taux
    decimal montant
    varchar statut
    uuid subscription_id FK
  }
  risk_limits {
    uuid id PK
    decimal exposition_max
    jsonb limites_symbole
    boolean bloque
    varchar motif
    uuid account_id FK "unique"
  }

  users ||--o{ trading_accounts : possede
  users ||--o{ notifications : recoit
  users |o--o{ audit_log : agit
  trading_accounts ||--o{ deals : contient
  trading_accounts ||--o{ account_snapshots : contient
  trading_accounts ||--o{ account_stats : contient
  trading_accounts ||--o| provider_profiles : publie
  trading_accounts ||--o{ copy_subscriptions : source
  trading_accounts ||--o{ copy_subscriptions : copieur
  copy_subscriptions ||--o{ copy_executions : trace
  bots ||--o{ bot_instances : instancie
  trading_accounts ||--o{ bot_instances : pilote
  bot_instances ||--o{ bot_logs : journalise

  users ||..o{ kyc_verifications : verifie
  users ||..o{ suitability_answers : repond
  users ||..o{ payment_methods : enregistre
  trading_accounts ||..o{ transactions : mouvemente
  payment_methods ||..o{ transactions : utilise
  copy_subscriptions ||..o| copy_mandates : encadre
  users ||..o{ copy_mandates : signe
  copy_subscriptions ||..o{ commissions : genere
  trading_accounts ||..o| risk_limits : limite
```
