-- =====================================================================
-- Plateforme de trading — script de création de la base (PostgreSQL 16)
-- Tiré du MLD (diagrammes/11-mld.md). Version indicative : les migrations
-- définitives seront générées par l'ORM retenu (point ouvert du DTAC).
-- 1re partie : 14 tables de la V1 démo. 2e partie : 7 tables «complet»,
-- ajoutées par migration sans modifier les tables de la V1.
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
  statut        VARCHAR(20)  NOT NULL DEFAULT 'actif'
                CHECK (statut IN ('actif', 'suspendu', 'supprime')),
  statut_kyc    VARCHAR(20)  NOT NULL DEFAULT 'non_requis'
                CHECK (statut_kyc IN ('non_requis', 'en_attente', 'valide', 'refuse')),
  created_at    TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE trading_accounts (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mt5_login       BIGINT        NOT NULL UNIQUE,
  type            VARCHAR(10)   NOT NULL DEFAULT 'demo' CHECK (type IN ('demo', 'reel')),
  groupe          VARCHAR(64)   NOT NULL,
  devise          CHAR(3)       NOT NULL DEFAULT 'EUR',
  solde_initial   NUMERIC(18,2) NOT NULL DEFAULT 10000.00,
  role            VARCHAR(20)   NOT NULL DEFAULT 'standard'  -- RoleCompte
                  CHECK (role IN ('standard', 'copieur', 'fournisseur')),
  pilote_par_bot  BOOLEAN       NOT NULL DEFAULT false,
  nom             VARCHAR(50)   NOT NULL,                  -- ajouté : champ name de l'OpenAPI
  statut          VARCHAR(10)   NOT NULL DEFAULT 'active'  -- ajouté : status de l'OpenAPI,
                  CHECK (statut IN ('active', 'archived', 'suspended')),  -- remplace « suspendu » du diagramme de classes
  user_id         UUID          NOT NULL REFERENCES users(id) ON DELETE CASCADE
);
CREATE INDEX ix_trading_accounts_user ON trading_accounts(user_id);

CREATE TABLE deals (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket      BIGINT        NOT NULL,
  symbole     VARCHAR(20)   NOT NULL,
  sens        VARCHAR(4)    NOT NULL CHECK (sens IN ('buy', 'sell')),
  volume      NUMERIC(12,2) NOT NULL CHECK (volume > 0),
  profit      NUMERIC(18,2),
  origine     VARCHAR(10)   NOT NULL DEFAULT 'manuel'
              CHECK (origine IN ('manuel', 'copie', 'bot')),
  cle_idempotence VARCHAR(64) UNIQUE,                    -- en-tête Idempotency-Key
  ouvert_le   TIMESTAMPTZ   NOT NULL,
  ferme_le    TIMESTAMPTZ,
  account_id  UUID          NOT NULL REFERENCES trading_accounts(id) ON DELETE CASCADE,
  UNIQUE (account_id, ticket)
);

-- Série temporelle : la clé primaire contient ts (exigé par TimescaleDB).
CREATE TABLE account_snapshots (
  id           UUID          NOT NULL DEFAULT gen_random_uuid(),
  ts           TIMESTAMPTZ   NOT NULL,
  solde        NUMERIC(18,2) NOT NULL,
  equite       NUMERIC(18,2) NOT NULL,
  marge        NUMERIC(18,2) NOT NULL,
  marge_libre  NUMERIC(18,2) NOT NULL,
  account_id   UUID          NOT NULL REFERENCES trading_accounts(id) ON DELETE CASCADE,
  PRIMARY KEY (id, ts)
);
CREATE INDEX ix_snapshots_account_ts ON account_snapshots(account_id, ts DESC);

CREATE TABLE account_stats (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  periode         VARCHAR(10)   NOT NULL CHECK (periode IN ('jour', 'semaine', 'mois', 'total')),
  rendement       NUMERIC(10,4),
  taux_reussite   NUMERIC(5,4),
  profit_factor   NUMERIC(10,4),
  drawdown_max    NUMERIC(10,4),
  account_id      UUID NOT NULL REFERENCES trading_accounts(id) ON DELETE CASCADE,
  UNIQUE (account_id, periode)
);

CREATE TABLE price_bars (
  id           BIGSERIAL,
  symbole      VARCHAR(20)   NOT NULL,
  unite_temps  VARCHAR(3)    NOT NULL
               CHECK (unite_temps IN ('M1','M5','M15','M30','H1','H4','D1','W1','MN')),
  ts           TIMESTAMPTZ   NOT NULL,
  ouverture    NUMERIC(18,5) NOT NULL,
  haut         NUMERIC(18,5) NOT NULL,
  bas          NUMERIC(18,5) NOT NULL,
  cloture      NUMERIC(18,5) NOT NULL,
  volume       NUMERIC(18,2) NOT NULL DEFAULT 0,
  PRIMARY KEY (id, ts),
  UNIQUE (symbole, unite_temps, ts)
);

CREATE TABLE provider_profiles (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  description   TEXT,
  actif_depuis  DATE    NOT NULL DEFAULT current_date,
  nb_copieurs   INTEGER NOT NULL DEFAULT 0 CHECK (nb_copieurs >= 0),
  visible       BOOLEAN NOT NULL DEFAULT true,
  account_id    UUID    NOT NULL UNIQUE REFERENCES trading_accounts(id) ON DELETE CASCADE
);

CREATE TABLE copy_subscriptions (
  id                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mode               VARCHAR(20)   NOT NULL CHECK (mode IN ('proportional', 'fixed_lot')),
  valeur             NUMERIC(18,4) NOT NULL CHECK (valeur > 0),
  stop_loss_pct      NUMERIC(5,2)  CHECK (stop_loss_pct > 0),
  take_profit_pct    NUMERIC(5,2)  CHECK (take_profit_pct > 0),
  perte_max          NUMERIC(18,2),
  statut             VARCHAR(20)   NOT NULL DEFAULT 'configured'
                     CHECK (statut IN ('configured', 'active', 'restarting', 'stopped_by_system', 'stopped')),
  source_account_id  UUID NOT NULL REFERENCES trading_accounts(id),
  copier_account_id  UUID NOT NULL REFERENCES trading_accounts(id) ON DELETE CASCADE,
  CHECK (source_account_id <> copier_account_id)
);

CREATE TABLE copy_executions (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket_source    BIGINT        NOT NULL,
  ticket_copie     BIGINT,
  volume           NUMERIC(12,2) NOT NULL,
  latence_ms       INTEGER       CHECK (latence_ms >= 0),
  statut           VARCHAR(10)   NOT NULL CHECK (statut IN ('execute', 'refuse')),
  motif_refus      VARCHAR(64),
  cle_idempotence  VARCHAR(64)   NOT NULL UNIQUE,
  subscription_id  UUID NOT NULL REFERENCES copy_subscriptions(id) ON DELETE CASCADE,
  UNIQUE (subscription_id, ticket_source)          -- idempotence de la réplication
);

CREATE TABLE bots (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nom                 VARCHAR(100) NOT NULL,
  description         TEXT,
  version             VARCHAR(20)  NOT NULL,
  schema_parametres   JSONB        NOT NULL,
  UNIQUE (nom, version)
);

CREATE TABLE bot_instances (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  parametres       JSONB         NOT NULL,
  perte_max_jour   NUMERIC(18,2) NOT NULL CHECK (perte_max_jour > 0),
  statut           VARCHAR(20)   NOT NULL DEFAULT 'configured'
                   CHECK (statut IN ('configured', 'active', 'restarting', 'stopped_by_system', 'stopped')),
  redemarrages     INTEGER       NOT NULL DEFAULT 0,
  bot_id           UUID NOT NULL REFERENCES bots(id),
  account_id       UUID NOT NULL REFERENCES trading_accounts(id) ON DELETE CASCADE
);

CREATE TABLE bot_logs (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ts               TIMESTAMPTZ NOT NULL DEFAULT now(),
  niveau           VARCHAR(10) NOT NULL CHECK (niveau IN ('info', 'warn', 'error')),
  signal           VARCHAR(20),
  ordre            JSONB,
  resultat         VARCHAR(64),
  cle_idempotence  VARCHAR(64),
  bot_instance_id  UUID NOT NULL REFERENCES bot_instances(id) ON DELETE CASCADE
);
CREATE INDEX ix_bot_logs_instance_ts ON bot_logs(bot_instance_id, ts DESC);

CREATE TABLE notifications (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  type        VARCHAR(40) NOT NULL,
  canal       VARCHAR(10) NOT NULL CHECK (canal IN ('in_app', 'email')),
  contenu     TEXT        NOT NULL,
  lu          BOOLEAN     NOT NULL DEFAULT false,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  user_id     UUID        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  subscription_id  UUID REFERENCES copy_subscriptions(id) ON DELETE SET NULL,
  bot_instance_id  UUID REFERENCES bot_instances(id) ON DELETE SET NULL
);

-- Journal d'audit : ajout seul. acteur_id est mis à NULL si l'utilisateur
-- est supprimé (RGPD) : la trace reste, sans lien vers la personne.
CREATE TABLE audit_log (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  action     VARCHAR(64)  NOT NULL,
  cible      VARCHAR(128) NOT NULL,
  avant      JSONB,
  apres      JSONB,
  ip         VARCHAR(45),
  ts         TIMESTAMPTZ  NOT NULL DEFAULT now(),
  acteur_id  UUID REFERENCES users(id) ON DELETE SET NULL
);

CREATE FUNCTION interdire_modification_audit() RETURNS trigger AS $$
BEGIN
  RAISE EXCEPTION 'audit_log est en ajout seul';
END;
$$ LANGUAGE plpgsql;

-- La purge des 30 jours (démo) passe par un rôle d'exploitation dédié :
-- le trigger bloque les UPDATE, et les DELETE sont réservés à ce rôle.
CREATE TRIGGER audit_log_ajout_seul
  BEFORE UPDATE ON audit_log
  FOR EACH ROW EXECUTE FUNCTION interdire_modification_audit();

-- TimescaleDB : hypertables et agrégats continus si l'extension est présente
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_available_extensions WHERE name = 'timescaledb') THEN
    CREATE EXTENSION IF NOT EXISTS timescaledb;
    PERFORM create_hypertable('account_snapshots', 'ts');
    PERFORM create_hypertable('price_bars', 'ts');
  ELSE
    RAISE NOTICE 'TimescaleDB absent : tables créées comme tables PostgreSQL classiques';
  END IF;
END;
$$;

-- ---------------------------------------------------------------------
-- «complet» — migration ajoutée après la V1
-- ---------------------------------------------------------------------

CREATE TABLE kyc_verifications (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  prestataire     VARCHAR(64) NOT NULL,
  statut          VARCHAR(20) NOT NULL CHECK (statut IN ('en_attente', 'valide', 'refuse')),
  niveau_risque   VARCHAR(10) CHECK (niveau_risque IN ('faible', 'moyen', 'eleve')),
  sanctions_ppe   BOOLEAN     NOT NULL DEFAULT false,
  verifie_le      TIMESTAMPTZ,
  user_id         UUID NOT NULL REFERENCES users(id)
);

CREATE TABLE suitability_answers (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reponses    JSONB       NOT NULL,
  score       INTEGER     NOT NULL,
  repondu_le  TIMESTAMPTZ NOT NULL DEFAULT now(),
  user_id     UUID NOT NULL REFERENCES users(id)
);

CREATE TABLE payment_methods (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  type                VARCHAR(10)  NOT NULL CHECK (type IN ('carte', 'virement')),
  titulaire           VARCHAR(255) NOT NULL,
  derniers4           CHAR(4),
  jeton_prestataire   VARCHAR(255) NOT NULL,       -- jamais de numéro de carte
  verifie             BOOLEAN      NOT NULL DEFAULT false,
  user_id             UUID NOT NULL REFERENCES users(id)
);

CREATE TABLE transactions (
  id                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  type               VARCHAR(10)   NOT NULL CHECK (type IN ('depot', 'retrait')),
  montant            NUMERIC(18,2) NOT NULL CHECK (montant > 0),
  devise             CHAR(3)       NOT NULL,
  statut             VARCHAR(20)   NOT NULL
                     CHECK (statut IN ('en_attente', 'a_valider', 'valide', 'confirme', 'refuse')),
  ref_prestataire    VARCHAR(128)  UNIQUE,
  created_at         TIMESTAMPTZ   NOT NULL DEFAULT now(),
  account_id         UUID NOT NULL REFERENCES trading_accounts(id),
  payment_method_id  UUID NOT NULL REFERENCES payment_methods(id)
);

CREATE TABLE copy_mandates (
  id                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  version            VARCHAR(20)  NOT NULL,
  signe_le           TIMESTAMPTZ  NOT NULL,
  preuve_signature   VARCHAR(255) NOT NULL,
  revoque_le         TIMESTAMPTZ,
  subscription_id    UUID NOT NULL UNIQUE REFERENCES copy_subscriptions(id),
  user_id            UUID NOT NULL REFERENCES users(id)
);

CREATE TABLE commissions (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  periode           VARCHAR(7)    NOT NULL,          -- AAAA-MM
  high_water_mark   NUMERIC(18,2) NOT NULL,
  taux              NUMERIC(5,4)  NOT NULL CHECK (taux >= 0 AND taux <= 1),
  montant           NUMERIC(18,2) NOT NULL DEFAULT 0,
  statut            VARCHAR(10)   NOT NULL CHECK (statut IN ('simulee', 'due', 'versee')),
  subscription_id   UUID NOT NULL REFERENCES copy_subscriptions(id),
  transaction_id    UUID UNIQUE REFERENCES transactions(id),   -- versement de la commission
  UNIQUE (subscription_id, periode)
);

CREATE TABLE risk_limits (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  exposition_max    NUMERIC(18,2),
  limites_symbole   JSONB,
  bloque            BOOLEAN NOT NULL DEFAULT false,
  motif             VARCHAR(255),
  account_id        UUID NOT NULL UNIQUE REFERENCES trading_accounts(id)
);
