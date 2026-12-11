# Dictionnaire de données — Plateforme de trading

Une ligne par colonne des 21 tables (167 colonnes) du [MLD](../diagrammes/11-mld.md). Types et contraintes : ceux du script [schema.sql](schema.sql) (PostgreSQL 16), dont ce dictionnaire est tiré. Noms en anglais et `snake_case`, descriptions en français. PK : clé primaire ; FK : clé étrangère ; UQ : valeur unique ; NN : obligatoire.

## `users`

Utilisateur de la plateforme. L'identité (mot de passe, TOTP) est chez Keycloak ; seule la référence et l'e-mail sont ici.

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant interne |
| `keycloak_id` | VARCHAR(64) | NN<br>UQ | Identifiant (sub) du compte Keycloak |
| `email` | VARCHAR(255) | NN<br>UQ | Adresse e-mail, seule donnée personnelle collectée en V1 |
| `status` | VARCHAR(20) | NN<br>défaut 'active'<br>valeurs : active, suspended, deleted | Actif, suspendu par un administrateur ou supprimé |
| `kyc_status` | VARCHAR(20) | NN<br>défaut 'not_required'<br>valeurs : not_required, pending, approved, rejected | «complet» État de la vérification d'identité ; not_required en V1 |
| `created_at` | TIMESTAMPTZ | NN<br>défaut now() | Date de première connexion |

## `trading_accounts`

Compte de trading MetaTrader 5 rattaché à un utilisateur (5 au maximum en démo).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant interne |
| `mt5_login` | BIGINT | NN<br>UQ | Numéro de compte MT5 (le mot de passe n'est jamais stocké) |
| `name` | VARCHAR(50) | NN | Nom donné par le trader (name dans l'OpenAPI) |
| `type` | VARCHAR(10) | NN<br>défaut 'demo'<br>valeurs : demo, live | demo en V1, live «complet» |
| `mt5_group` | VARCHAR(64) | NN | Groupe MT5, qui fixe le levier (30:1 forex, 20:1 or) ; « group » est un mot réservé SQL |
| `currency` | CHAR(3) | NN<br>défaut 'EUR' | Devise du compte |
| `initial_balance` | NUMERIC(18,2) | NN<br>défaut 10000.00 | 10 000 € en démo, sert à la réinitialisation |
| `role` | VARCHAR(20) | NN<br>défaut 'standard'<br>valeurs : standard, follower, provider | Rôle du compte (AccountRole) |
| `bot_driven` | BOOLEAN | NN<br>défaut false | Vrai si un bot passe les ordres (badge « bot ») |
| `status` | VARCHAR(10) | NN<br>défaut 'active'<br>valeurs : active, archived, suspended | active, archived après réinitialisation, suspended par un administrateur |
| `user_id` | UUID | NN<br>FK → `users` | Propriétaire |

## `deals`

Copie locale de l'historique MT5, pour l'analyse et l'export CSV. MT5 reste la source de vérité.

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant interne |
| `mt5_ticket` | BIGINT | NN<br>UQ (account_id, mt5_ticket) | Ticket MT5 de l'opération |
| `symbol` | VARCHAR(20) | NN | Instrument, ex. XAUUSD |
| `side` | VARCHAR(4) | NN<br>valeurs : buy, sell | buy ou sell |
| `volume` | NUMERIC(12,2) | NN | Volume en lots |
| `profit` | NUMERIC(18,2) |  | Résultat réalisé, renseigné à la clôture |
| `source` | VARCHAR(10) | NN<br>défaut 'manual'<br>valeurs : manual, copy, bot | manual, copy ou bot |
| `opened_at` | TIMESTAMPTZ | NN | Date d'ouverture |
| `closed_at` | TIMESTAMPTZ |  | Date de clôture, vide si la position est ouverte |
| `idempotency_key` | VARCHAR(64) | UQ | Clé Idempotency-Key de l'ordre : un ordre rejoué ne crée pas une seconde opération |
| `account_id` | UUID | NN<br>UQ (account_id, mt5_ticket)<br>FK → `trading_accounts` | Compte concerné |

## `account_snapshots`

Instantané de chaque compte, pris chaque minute (DEV-ANA-01). Hypertable TimescaleDB.

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK (id, taken_at) | Identifiant |
| `taken_at` | TIMESTAMPTZ | PK (id, taken_at) | Horodatage de l'instantané |
| `balance` | NUMERIC(18,2) | NN | Solde |
| `equity` | NUMERIC(18,2) | NN | Équité (solde + P&L ouvert) |
| `margin` | NUMERIC(18,2) | NN | Marge utilisée |
| `free_margin` | NUMERIC(18,2) | NN | Marge libre |
| `account_id` | UUID | NN<br>FK → `trading_accounts` | Compte |

## `account_stats`

Statistiques recalculées à chaque clôture de position (ANA-03, ANA-05).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `period` | VARCHAR(10) | NN<br>UQ (account_id, period)<br>valeurs : day, week, month, all | day, week, month ou all |
| `return_percent` | NUMERIC(10,4) |  | Rendement de la période (ratio) |
| `win_rate` | NUMERIC(5,4) |  | Part des positions gagnantes |
| `profit_factor` | NUMERIC(10,4) |  | Gains bruts / pertes brutes |
| `max_drawdown` | NUMERIC(10,4) |  | Baisse maximale depuis un sommet d'équité |
| `account_id` | UUID | NN<br>UQ (account_id, period)<br>FK → `trading_accounts` | Compte |

## `price_bars`

Bougies de prix communes à tous, agrégées de M1 à MN (PRX-04). Hypertable TimescaleDB.

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | BIGSERIAL | PK (id, start_at) | Identifiant |
| `symbol` | VARCHAR(20) | NN<br>UQ (symbol, timeframe, start_at) | Instrument |
| `timeframe` | VARCHAR(3) | NN<br>UQ (symbol, timeframe, start_at)<br>valeurs : M1,M5,M15,M30,H1,H4,D1,W1,MN | Unité de temps, M1 à MN |
| `start_at` | TIMESTAMPTZ | PK (id, start_at)<br>UQ (symbol, timeframe, start_at) | Début de la bougie |
| `open` | NUMERIC(18,5) | NN | Prix d'ouverture |
| `high` | NUMERIC(18,5) | NN | Plus haut |
| `low` | NUMERIC(18,5) | NN | Plus bas |
| `close` | NUMERIC(18,5) | NN | Prix de clôture |
| `volume` | NUMERIC(18,2) | NN<br>défaut 0 | Volume échangé |

## `provider_profiles`

Profil public d'un compte fournisseur, visible dans le catalogue (CPY-01).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `description` | TEXT |  | Stratégie décrite par le fournisseur |
| `active_since` | DATE | NN<br>défaut current_date | Ancienneté affichée |
| `followers` | INTEGER | NN<br>défaut 0 | Nombre de copies actives |
| `visible` | BOOLEAN | NN<br>défaut true | Faux si le profil est masqué ou retiré |
| `account_id` | UUID | NN<br>UQ<br>FK → `trading_accounts` | Compte publié (un profil par compte) |

## `copy_subscriptions`

Copie d'un fournisseur par un compte copieur (CPY-02 à CPY-05).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `mode` | VARCHAR(20) | NN<br>valeurs : proportional, fixed_lot | proportional ou fixed_lot, comme l'OpenAPI |
| `ratio` | NUMERIC(8,4) |  | Ratio de copie, en mode proportional |
| `fixed_lot` | NUMERIC(12,2) |  | Lot fixe, en mode fixed_lot |
| `stop_loss_pct` | NUMERIC(5,2) |  | Stop Loss appliqué aux positions copiées, en % |
| `take_profit_pct` | NUMERIC(5,2) |  | Take Profit appliqué aux positions copiées, en % |
| `max_loss` | NUMERIC(18,2) |  | Perte au-delà de laquelle la copie s'arrête |
| `status` | VARCHAR(20) | NN<br>défaut 'configured'<br>valeurs : configured, active, restarting, stopped_by_system, stopped | États du diagramme d'états-transitions (RunStatus) |
| `stop_reason` | VARCHAR(64) |  | Motif du dernier arrêt par le système |
| `source_account_id` | UUID | NN<br>FK → `trading_accounts` | Compte du fournisseur |
| `follower_account_id` | UUID | NN<br>FK → `trading_accounts` | Compte du copieur |

## `copy_executions`

Trace de chaque ordre répliqué ou refusé, avec sa latence (cible < 1 s).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `source_ticket` | BIGINT | NN<br>UQ (subscription_id, source_ticket) | Ticket de l'ordre du fournisseur |
| `copy_ticket` | BIGINT |  | Ticket de l'ordre copié, vide si refusé |
| `volume` | NUMERIC(12,2) | NN | Volume calculé pour le copieur |
| `latency_ms` | INTEGER |  | Délai entre l'ordre source et l'ordre copié |
| `status` | VARCHAR(10) | NN<br>valeurs : executed, rejected | executed ou rejected |
| `reject_reason` | VARCHAR(64) |  | Code métier du refus, ex. INSUFFICIENT_MARGIN |
| `idempotency_key` | VARCHAR(64) | NN<br>UQ | Clé envoyée au pont MT5 pour l'ordre copié |
| `subscription_id` | UUID | NN<br>UQ (subscription_id, source_ticket)<br>FK → `copy_subscriptions` | Copie concernée |

## `bots`

Catalogue interne des bots (BOT-01).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `name` | VARCHAR(100) | NN<br>UQ (name, version) | Nom du bot |
| `description` | TEXT |  | Stratégie et risques |
| `version` | VARCHAR(20) | NN<br>UQ (name, version) | Version de la stratégie |
| `parameter_schema` | JSONB | NN | Schéma JSON des paramètres réglables |

## `bot_instances`

Bot activé par un trader sur un de ses comptes (BOT-02 à BOT-04).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `parameters` | JSONB | NN | Paramètres choisis, validés par le schéma du bot |
| `max_daily_loss` | NUMERIC(18,2) | NN | Perte journalière qui arrête le bot |
| `status` | VARCHAR(20) | NN<br>défaut 'configured'<br>valeurs : configured, active, restarting, stopped_by_system, stopped | États du diagramme d'états-transitions (RunStatus) |
| `restarts` | INTEGER | NN<br>défaut 0 | Compteur de relances ; 3 plantages en 10 min arrêtent le bot (DEV-BOT-01) |
| `stop_reason` | VARCHAR(64) |  | Motif du dernier arrêt par le système |
| `bot_id` | UUID | NN<br>FK → `bots` | Bot du catalogue |
| `account_id` | UUID | NN<br>FK → `trading_accounts` | Compte piloté |

## `bot_logs`

Journal de chaque instance : signaux, ordres, résultats (BOT-05).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `logged_at` | TIMESTAMPTZ | NN<br>défaut now() | Horodatage |
| `level` | VARCHAR(10) | NN<br>valeurs : info, warn, error | info, warn ou error |
| `signal` | VARCHAR(20) |  | Signal calculé (achat, vente, rien) |
| `order_data` | JSONB |  | Ordre envoyé, au format JSON ; « order » est un mot réservé SQL |
| `result` | VARCHAR(64) |  | Résultat ou code de refus |
| `idempotency_key` | VARCHAR(64) |  | Clé de l'ordre envoyé par le bot |
| `bot_instance_id` | UUID | NN<br>FK → `bot_instances` | Instance concernée |

## `notifications`

Notifications in-app et e-mail (NOT-01).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `type` | VARCHAR(40) | NN | Type de l'OpenAPI : order_filled, margin_call, copy_stopped… |
| `channel` | VARCHAR(10) | NN<br>valeurs : in_app, email | in_app ou email |
| `body` | TEXT | NN | Texte affiché |
| `read` | BOOLEAN | NN<br>défaut false | Vrai une fois lue |
| `created_at` | TIMESTAMPTZ | NN<br>défaut now() | Date d'envoi |
| `user_id` | UUID | NN<br>FK → `users` | Destinataire |
| `subscription_id` | UUID | FK → `copy_subscriptions` | Copie concernée, le cas échéant |
| `bot_instance_id` | UUID | FK → `bot_instances` | Bot concerné, le cas échéant |

## `audit_log`

Journal des actions sensibles, en ajout seul (DEV-BO-01, DEV-REG-02). Conservé 30 jours en démo, 5 ans «complet».

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `action` | VARCHAR(64) | NN | Action, ex. suspend_user |
| `target_type` | VARCHAR(40) | NN | Type de la cible : user, copy_subscription, bot_instance… |
| `target_id` | VARCHAR(64) | NN | Identifiant de la cible |
| `before_data` | JSONB |  | État avant l'action |
| `after_data` | JSONB |  | État après l'action |
| `source_ip` | VARCHAR(45) |  | Adresse IP de l'acteur |
| `logged_at` | TIMESTAMPTZ | NN<br>défaut now() | Horodatage |
| `actor_id` | UUID | FK → `users` | Auteur ; vide si son compte a été supprimé |

## `kyc_verifications` «complet»

Vérification d'identité par le prestataire KYC (KYC-01 à 03).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `provider` | VARCHAR(64) | NN | Nom du prestataire |
| `status` | VARCHAR(20) | NN<br>valeurs : pending, approved, rejected | pending, approved ou rejected |
| `risk_level` | VARCHAR(10) | valeurs : low, medium, high | Niveau de risque anti-blanchiment |
| `sanctions_pep` | BOOLEAN | NN<br>défaut false | Résultat du filtrage sanctions et personnes politiquement exposées |
| `verified_at` | TIMESTAMPTZ |  | Date de la vérification |
| `user_id` | UUID | NN<br>FK → `users` | Utilisateur |

## `suitability_answers` «complet»

Questionnaire d'adéquation avant un compte réel.

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `answers` | JSONB | NN | Réponses au format JSON |
| `score` | INTEGER | NN | Score obtenu |
| `answered_at` | TIMESTAMPTZ | NN<br>défaut now() | Date |
| `user_id` | UUID | NN<br>FK → `users` | Utilisateur |

## `payment_methods` «complet»

Moyen de paiement enregistré ; seule la référence du prestataire est stockée.

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `type` | VARCHAR(15) | NN<br>valeurs : card, bank_transfer | card ou bank_transfer |
| `holder` | VARCHAR(255) | NN | Nom du titulaire, comparé à celui du client |
| `last4` | CHAR(4) |  | 4 derniers chiffres, pour l'affichage |
| `provider_token` | VARCHAR(255) | NN | Jeton du prestataire de paiement |
| `verified` | BOOLEAN | NN<br>défaut false | Vrai si le titulaire correspond |
| `user_id` | UUID | NN<br>FK → `users` | Utilisateur |

## `transactions` «complet»

Dépôts et retraits (S6).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `type` | VARCHAR(10) | NN<br>valeurs : deposit, withdrawal | deposit ou withdrawal |
| `amount` | NUMERIC(18,2) | NN | Montant |
| `currency` | CHAR(3) | NN | Devise |
| `status` | VARCHAR(20) | NN<br>valeurs : pending, to_approve, approved, confirmed, rejected | pending, to_approve (1re validation), approved (2e validation), confirmed ou rejected |
| `provider_ref` | VARCHAR(128) | UQ | Référence du prestataire, unique (anti-doublon des webhooks) |
| `created_at` | TIMESTAMPTZ | NN<br>défaut now() | Date de la demande |
| `first_approver_id` | UUID | FK → `users` | Premier responsable qui a validé le retrait |
| `second_approver_id` | UUID | FK → `users` | Second responsable, obligatoirement différent du premier |
| `account_id` | UUID | NN<br>FK → `trading_accounts` | Compte crédité ou débité |
| `payment_method_id` | UUID | NN<br>FK → `payment_methods` | Moyen de paiement utilisé |

## `copy_mandates` «complet»

Mandats de copie signés avant une copie sur compte réel (CPY-07). Historique conservé ; un seul mandat actif par copie.

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `version` | VARCHAR(20) | NN | Version du mandat signé |
| `signed_at` | TIMESTAMPTZ | NN | Date de signature |
| `signature_proof` | VARCHAR(255) | NN | Preuve de signature électronique |
| `revoked_at` | TIMESTAMPTZ |  | Date de révocation ; vide = mandat actif |
| `subscription_id` | UUID | NN<br>FK → `copy_subscriptions` | Copie encadrée (plusieurs mandats dans le temps) |
| `user_id` | UUID | NN<br>FK → `users` | Signataire |

## `commissions` «complet»

Commission mensuelle du fournisseur, calculée sur high-water mark (CPY-04, CPY-06).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `period` | VARCHAR(7) | NN<br>UQ (subscription_id, period) | Mois au format AAAA-MM |
| `high_water_mark` | NUMERIC(18,2) | NN | Plus haut d'équité déjà commissionné |
| `rate` | NUMERIC(5,4) | NN | Taux de commission |
| `amount` | NUMERIC(18,2) | NN<br>défaut 0 | Montant dû |
| `status` | VARCHAR(10) | NN<br>valeurs : simulated, due, paid | simulated en démo, due ou paid |
| `subscription_id` | UUID | NN<br>UQ (subscription_id, period)<br>FK → `copy_subscriptions` | Copie concernée |
| `transaction_id` | UUID | UQ<br>FK → `transactions` | Transaction qui verse la commission |

## `risk_limits` «complet»

Limites de risque d'un compte réel (DEV-RSK-01).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `max_exposure` | NUMERIC(18,2) |  | Exposition maximale autorisée |
| `symbol_limits` | JSONB |  | Limites par symbole, au format JSON |
| `blocked` | BOOLEAN | NN<br>défaut false | Vrai si le compte est bloqué |
| `reason` | VARCHAR(255) |  | Motif du blocage |
| `account_id` | UUID | NN<br>UQ<br>FK → `trading_accounts` | Compte |
