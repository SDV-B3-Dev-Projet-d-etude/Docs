-- =====================================================================
-- Plateforme de trading — script de création de la base (PostgreSQL 16)
-- Source du MLD (diagrammes/11-mld.md) et du dictionnaire de données.
-- Version indicative : les migrations définitives seront générées par
-- l'ORM retenu. 1re partie : 14 tables de la V1 démo. 2e partie : 7 tables
-- «complet», ajoutées par migration sans modifier celles de la V1.
-- Convention : noms en anglais, snake_case, comme l'OpenAPI et le code.
-- Montants en NUMERIC (jamais de flottant), dates en TIMESTAMPTZ (UTC).
-- =====================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;          -- gen_random_uuid()

-- ---------------------------------------------------------------------
-- V1 démo
-- ---------------------------------------------------------------------

CREATE TABLE users (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  keycloak_id   VARCHAR(64)  NOT NULL UNIQUE,
  email         VARCHAR(255) NOT NULL UNIQUE,
  status        VARCHAR(20)  NOT NULL DEFAULT 'active'
                CHECK (status IN ('active', 'suspended', 'deleted')),
  kyc_status    VARCHAR(20)  NOT NULL DEFAULT 'not_required'
                CHECK (kyc_status IN ('not_required', 'pending', 'approved', 'rejected')),
  created_at    TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE trading_accounts (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mt5_login        BIGINT        NOT NULL UNIQUE,
  name             VARCHAR(50)   NOT NULL,
  type             VARCHAR(10)   NOT NULL DEFAULT 'demo' CHECK (type IN ('demo', 'live')),
  mt5_group        VARCHAR(64)   NOT NULL,
  currency         CHAR(3)       NOT NULL DEFAULT 'EUR',
  initial_balance  NUMERIC(18,2) NOT NULL DEFAULT 10000.00,
  role             VARCHAR(20)   NOT NULL DEFAULT 'standard'
                   CHECK (role IN ('standard', 'follower', 'provider')),
  bot_driven       BOOLEAN       NOT NULL DEFAULT false,
  status           VARCHAR(10)   NOT NULL DEFAULT 'active'
                   CHECK (status IN ('active', 'archived', 'suspended')),
  user_id          UUID          NOT NULL REFERENCES users(id) ON DELETE CASCADE
);
CREATE INDEX ix_trading_accounts_user ON trading_accounts(user_id);

CREATE TABLE deals (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mt5_ticket       BIGINT        NOT NULL,
  symbol           VARCHAR(20)   NOT NULL,
  side             VARCHAR(4)    NOT NULL CHECK (side IN ('buy', 'sell')),
  volume           NUMERIC(12,2) NOT NULL CHECK (volume > 0),
  profit           NUMERIC(18,2),
  source           VARCHAR(10)   NOT NULL DEFAULT 'manual'
                   CHECK (source IN ('manual', 'copy', 'bot')),
  opened_at        TIMESTAMPTZ   NOT NULL,
  closed_at        TIMESTAMPTZ,
  idempotency_key  VARCHAR(64)   UNIQUE,                 -- en-tête Idempotency-Key
  account_id       UUID          NOT NULL REFERENCES trading_accounts(id) ON DELETE CASCADE,
  UNIQUE (account_id, mt5_ticket)
);

-- Série temporelle : la clé primaire contient taken_at (exigé par TimescaleDB).
CREATE TABLE account_snapshots (
  id           UUID          NOT NULL DEFAULT gen_random_uuid(),
  taken_at     TIMESTAMPTZ   NOT NULL,
  balance      NUMERIC(18,2) NOT NULL,
  equity       NUMERIC(18,2) NOT NULL,
  margin       NUMERIC(18,2) NOT NULL,
  free_margin  NUMERIC(18,2) NOT NULL,
  account_id   UUID          NOT NULL REFERENCES trading_accounts(id) ON DELETE CASCADE,
  PRIMARY KEY (id, taken_at)
);
CREATE INDEX ix_snapshots_account_time ON account_snapshots(account_id, taken_at DESC);

CREATE TABLE account_stats (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  period          VARCHAR(10)   NOT NULL CHECK (period IN ('day', 'week', 'month', 'all')),
  return_percent  NUMERIC(10,4),
  win_rate        NUMERIC(5,4),
  profit_factor   NUMERIC(10,4),
  max_drawdown    NUMERIC(10,4),
  account_id      UUID NOT NULL REFERENCES trading_accounts(id) ON DELETE CASCADE,
  UNIQUE (account_id, period)
);

CREATE TABLE price_bars (
  id         BIGSERIAL,
  symbol     VARCHAR(20)   NOT NULL,
  timeframe  VARCHAR(3)    NOT NULL
             CHECK (timeframe IN ('M1','M5','M15','M30','H1','H4','D1','W1','MN')),
  start_at   TIMESTAMPTZ   NOT NULL,
  open       NUMERIC(18,5) NOT NULL,
  high       NUMERIC(18,5) NOT NULL,
  low        NUMERIC(18,5) NOT NULL,
  close      NUMERIC(18,5) NOT NULL,
  volume     NUMERIC(18,2) NOT NULL DEFAULT 0,
  PRIMARY KEY (id, start_at),
  UNIQUE (symbol, timeframe, start_at)
);

CREATE TABLE provider_profiles (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  description   TEXT,
  active_since  DATE    NOT NULL DEFAULT current_date,
  followers     INTEGER NOT NULL DEFAULT 0 CHECK (followers >= 0),
  visible       BOOLEAN NOT NULL DEFAULT true,
  account_id    UUID    NOT NULL UNIQUE REFERENCES trading_accounts(id) ON DELETE CASCADE
);

CREATE TABLE copy_subscriptions (
  id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mode                 VARCHAR(20)   NOT NULL CHECK (mode IN ('proportional', 'fixed_lot')),
  ratio                NUMERIC(8,4)  CHECK (ratio > 0),
  fixed_lot            NUMERIC(12,2) CHECK (fixed_lot > 0),
  stop_loss_pct        NUMERIC(5,2)  CHECK (stop_loss_pct > 0),
  take_profit_pct      NUMERIC(5,2)  CHECK (take_profit_pct > 0),
  max_loss             NUMERIC(18,2),
  status               VARCHAR(20)   NOT NULL DEFAULT 'configured'
                       CHECK (status IN ('configured', 'active', 'restarting', 'stopped_by_system', 'stopped')),
  stop_reason          VARCHAR(64),
  source_account_id    UUID NOT NULL REFERENCES trading_accounts(id),
  follower_account_id  UUID NOT NULL REFERENCES trading_accounts(id) ON DELETE CASCADE,
  CHECK (source_account_id <> follower_account_id),
  CHECK ((mode = 'proportional' AND ratio IS NOT NULL) OR (mode = 'fixed_lot' AND fixed_lot IS NOT NULL))
);

CREATE TABLE copy_executions (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_ticket    BIGINT        NOT NULL,
  copy_ticket      BIGINT,
  volume           NUMERIC(12,2) NOT NULL,
  latency_ms       INTEGER       CHECK (latency_ms >= 0),
  status           VARCHAR(10)   NOT NULL CHECK (status IN ('executed', 'rejected')),
  reject_reason    VARCHAR(64),
  idempotency_key  VARCHAR(64)   NOT NULL UNIQUE,
  subscription_id  UUID NOT NULL REFERENCES copy_subscriptions(id) ON DELETE CASCADE,
  UNIQUE (subscription_id, source_ticket)          -- idempotence de la réplication
);

CREATE TABLE bots (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name              VARCHAR(100) NOT NULL,
  description       TEXT,
  version           VARCHAR(20)  NOT NULL,
  parameter_schema  JSONB        NOT NULL,
  UNIQUE (name, version)
);

CREATE TABLE bot_instances (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  parameters      JSONB         NOT NULL,
  max_daily_loss  NUMERIC(18,2) NOT NULL CHECK (max_daily_loss > 0),
  status          VARCHAR(20)   NOT NULL DEFAULT 'configured'
                  CHECK (status IN ('configured', 'active', 'restarting', 'stopped_by_system', 'stopped')),
  restarts        INTEGER       NOT NULL DEFAULT 0,
  stop_reason     VARCHAR(64),
  bot_id          UUID NOT NULL REFERENCES bots(id),
  account_id      UUID NOT NULL REFERENCES trading_accounts(id) ON DELETE CASCADE
);

CREATE TABLE bot_logs (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  logged_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
  level            VARCHAR(10) NOT NULL CHECK (level IN ('info', 'warn', 'error')),
  signal           VARCHAR(20),
  order_data       JSONB,                              -- « order » est un mot réservé SQL
  result           VARCHAR(64),
  idempotency_key  VARCHAR(64),
  bot_instance_id  UUID NOT NULL REFERENCES bot_instances(id) ON DELETE CASCADE
);
CREATE INDEX ix_bot_logs_instance_time ON bot_logs(bot_instance_id, logged_at DESC);

CREATE TABLE notifications (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  type             VARCHAR(40) NOT NULL,
  channel          VARCHAR(10) NOT NULL CHECK (channel IN ('in_app', 'email')),
  body             TEXT        NOT NULL,
  read             BOOLEAN     NOT NULL DEFAULT false,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
  user_id          UUID        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  subscription_id  UUID REFERENCES copy_subscriptions(id) ON DELETE SET NULL,
  bot_instance_id  UUID REFERENCES bot_instances(id) ON DELETE SET NULL
);

-- Journal d'audit : ajout seul. actor_id est mis à NULL si l'utilisateur
-- est supprimé (RGPD) : la trace reste, sans lien vers la personne.
CREATE TABLE audit_log (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  action       VARCHAR(64)  NOT NULL,
  target_type  VARCHAR(40)  NOT NULL,
  target_id    VARCHAR(64)  NOT NULL,
  before_data  JSONB,
  after_data   JSONB,
  source_ip    VARCHAR(45),
  logged_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),
  actor_id     UUID REFERENCES users(id) ON DELETE SET NULL
);

CREATE FUNCTION forbid_audit_update() RETURNS trigger AS $$
BEGIN
  RAISE EXCEPTION 'audit_log est en ajout seul';
END;
$$ LANGUAGE plpgsql;

-- La purge des 30 jours (démo) passe par un rôle d'exploitation dédié :
-- le trigger bloque les UPDATE, et les DELETE sont réservés à ce rôle.
CREATE TRIGGER audit_log_append_only
  BEFORE UPDATE ON audit_log
  FOR EACH ROW EXECUTE FUNCTION forbid_audit_update();

-- TimescaleDB : hypertables si l'extension est présente
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_available_extensions WHERE name = 'timescaledb') THEN
    CREATE EXTENSION IF NOT EXISTS timescaledb;
    PERFORM create_hypertable('account_snapshots', 'taken_at');
    PERFORM create_hypertable('price_bars', 'start_at');
  ELSE
    RAISE NOTICE 'TimescaleDB absent : tables créées comme tables PostgreSQL classiques';
  END IF;
END;
$$;

-- ---------------------------------------------------------------------
-- «complet» — migration ajoutée après la V1
-- ---------------------------------------------------------------------

CREATE TABLE kyc_verifications (
  id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  provider       VARCHAR(64) NOT NULL,
  status         VARCHAR(20) NOT NULL CHECK (status IN ('pending', 'approved', 'rejected')),
  risk_level     VARCHAR(10) CHECK (risk_level IN ('low', 'medium', 'high')),
  sanctions_pep  BOOLEAN     NOT NULL DEFAULT false,
  verified_at    TIMESTAMPTZ,
  user_id        UUID NOT NULL REFERENCES users(id)
);

CREATE TABLE suitability_answers (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  answers      JSONB       NOT NULL,
  score        INTEGER     NOT NULL,
  answered_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  user_id      UUID NOT NULL REFERENCES users(id)
);

CREATE TABLE payment_methods (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  type            VARCHAR(15)  NOT NULL CHECK (type IN ('card', 'bank_transfer')),
  holder          VARCHAR(255) NOT NULL,
  last4           CHAR(4),
  provider_token  VARCHAR(255) NOT NULL,              -- jamais de numéro de carte
  verified        BOOLEAN      NOT NULL DEFAULT false,
  user_id         UUID NOT NULL REFERENCES users(id)
);

CREATE TABLE transactions (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  type                VARCHAR(10)   NOT NULL CHECK (type IN ('deposit', 'withdrawal')),
  amount              NUMERIC(18,2) NOT NULL CHECK (amount > 0),
  currency            CHAR(3)       NOT NULL,
  status              VARCHAR(20)   NOT NULL
                      CHECK (status IN ('pending', 'to_approve', 'approved', 'confirmed', 'rejected')),
  provider_ref        VARCHAR(128)  UNIQUE,
  created_at          TIMESTAMPTZ   NOT NULL DEFAULT now(),
  first_approver_id   UUID REFERENCES users(id),
  second_approver_id  UUID REFERENCES users(id),
  account_id          UUID NOT NULL REFERENCES trading_accounts(id),
  payment_method_id   UUID NOT NULL REFERENCES payment_methods(id),
  CHECK (second_approver_id IS NULL OR second_approver_id <> first_approver_id)  -- deux responsables différents
);

CREATE TABLE copy_mandates (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  version          VARCHAR(20)  NOT NULL,
  signed_at        TIMESTAMPTZ  NOT NULL,
  signature_proof  VARCHAR(255) NOT NULL,
  revoked_at       TIMESTAMPTZ,
  subscription_id  UUID NOT NULL REFERENCES copy_subscriptions(id),
  user_id          UUID NOT NULL REFERENCES users(id)
);
-- Historique des mandats, mais un seul actif (non révoqué) par copie.
CREATE UNIQUE INDEX ux_copy_mandates_active ON copy_mandates(subscription_id) WHERE revoked_at IS NULL;

CREATE TABLE commissions (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  period           VARCHAR(7)    NOT NULL,          -- AAAA-MM
  high_water_mark  NUMERIC(18,2) NOT NULL,
  rate             NUMERIC(5,4)  NOT NULL CHECK (rate >= 0 AND rate <= 1),
  amount           NUMERIC(18,2) NOT NULL DEFAULT 0,
  status           VARCHAR(10)   NOT NULL CHECK (status IN ('simulated', 'due', 'paid')),
  subscription_id  UUID NOT NULL REFERENCES copy_subscriptions(id),
  transaction_id   UUID UNIQUE REFERENCES transactions(id),   -- versement de la commission
  UNIQUE (subscription_id, period)
);

CREATE TABLE risk_limits (
  id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  max_exposure   NUMERIC(18,2),
  symbol_limits  JSONB,
  blocked        BOOLEAN NOT NULL DEFAULT false,
  reason         VARCHAR(255),
  account_id     UUID NOT NULL UNIQUE REFERENCES trading_accounts(id)
);
