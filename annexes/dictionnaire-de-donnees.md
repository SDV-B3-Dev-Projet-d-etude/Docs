# Dictionnaire de données — Plateforme de trading

Une ligne par colonne des 21 tables du [MLD](../diagrammes/11-mld.md). Les types et contraintes sont ceux du script [schema.sql](schema.sql) (PostgreSQL 16). PK : clé primaire ; FK : clé étrangère ; UQ : valeur unique ; NN : obligatoire.

Écarts avec le MLD, à reporter dans le MLD après accord de l'équipe : `trading_accounts.nom` et `trading_accounts.statut` sont ajoutés pour suivre l'OpenAPI (`name`, `status`) ; `statut` remplace l'attribut `suspendu` du diagramme de classes.

## `users`

Utilisateur de la plateforme. L'identité (mot de passe, TOTP) est chez Keycloak ; seule la référence et l'e-mail sont ici.

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant interne |
| `keycloak_id` | VARCHAR(64) | NN<br>UQ | Identifiant (sub) du compte Keycloak |
| `email` | VARCHAR(255) | NN<br>UQ | Adresse e-mail, seule donnée personnelle collectée en V1 |
| `statut` | VARCHAR(20) | NN<br>défaut 'actif'<br>valeurs : actif, suspendu, supprime | actif, suspendu par un administrateur ou supprimé |
| `statut_kyc` | VARCHAR(20) | NN<br>défaut 'non_requis'<br>valeurs : non_requis, en_attente, valide, refuse | «complet» État de la vérification d'identité ; non_requis en V1 |
| `created_at` | TIMESTAMPTZ | NN<br>défaut now() | Date de première connexion |

## `trading_accounts`

Compte de trading MetaTrader 5 rattaché à un utilisateur (5 au maximum en démo).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant interne |
| `mt5_login` | BIGINT | NN<br>UQ | Numéro de compte MT5 (le mot de passe n'est jamais stocké) |
| `type` | VARCHAR(10) | NN<br>défaut 'demo'<br>valeurs : demo, reel | demo en V1, reel «complet» |
| `groupe` | VARCHAR(64) | NN | Groupe MT5, qui fixe le levier (30:1 forex, 20:1 or) |
| `devise` | CHAR(3) | NN<br>défaut 'EUR' | Devise du compte |
| `solde_initial` | NUMERIC(18,2) | NN<br>défaut 10000.00 | 10 000 € en démo, sert à la réinitialisation |
| `role` | VARCHAR(20) | NN<br>défaut 'standard'<br>valeurs : standard, copieur, fournisseur | Rôle du compte (`RoleCompte` du diagramme de classes) |
| `pilote_par_bot` | BOOLEAN | NN<br>défaut false | Vrai si un bot passe les ordres (badge « bot ») |
| `nom` | VARCHAR(50) | NN | Nom donné par le trader (champ name de l'OpenAPI) |
| `statut` | VARCHAR(10) | NN<br>défaut 'active'<br>valeurs : active, archived, suspended | active, archived après réinitialisation, suspended par un administrateur |
| `user_id` | UUID | NN<br>FK → `users` | Propriétaire |

## `deals`

Copie locale de l'historique MT5, pour l'analyse et l'export CSV. MT5 reste la source de vérité.

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant interne |
| `ticket` | BIGINT | NN<br>UQ (account_id, ticket) | Ticket MT5 de l'opération |
| `symbole` | VARCHAR(20) | NN | Instrument, ex. XAUUSD |
| `sens` | VARCHAR(4) | NN<br>valeurs : buy, sell | buy ou sell |
| `volume` | NUMERIC(12,2) | NN | Volume en lots |
| `profit` | NUMERIC(18,2) |  | Résultat réalisé, renseigné à la clôture |
| `origine` | VARCHAR(10) | NN<br>défaut 'manuel'<br>valeurs : manuel, copie, bot | manuel, copie ou bot |
| `cle_idempotence` | VARCHAR(64) | UQ | Clé `Idempotency-Key` de l'ordre : un ordre rejoué ne crée pas une seconde opération |
| `ouvert_le` | TIMESTAMPTZ | NN | Date d'ouverture |
| `ferme_le` | TIMESTAMPTZ |  | Date de clôture, vide si la position est ouverte |
| `account_id` | UUID | NN<br>UQ (account_id, ticket)<br>FK → `trading_accounts` | Compte concerné |

## `account_snapshots`

Instantané de chaque compte, pris chaque minute (DEV-ANA-01). Hypertable TimescaleDB.

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK (id, ts) | Identifiant |
| `ts` | TIMESTAMPTZ | PK (id, ts)<br>NN | Horodatage de l'instantané |
| `solde` | NUMERIC(18,2) | NN | Solde |
| `equite` | NUMERIC(18,2) | NN | Équité (solde + P&L ouvert) |
| `marge` | NUMERIC(18,2) | NN | Marge utilisée |
| `marge_libre` | NUMERIC(18,2) | NN | Marge libre |
| `account_id` | UUID | NN<br>FK → `trading_accounts` | Compte |

## `account_stats`

Statistiques recalculées à chaque clôture de position (ANA-03, ANA-05).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `periode` | VARCHAR(10) | NN<br>UQ (account_id, periode)<br>valeurs : jour, semaine, mois, total | jour, semaine, mois ou total |
| `rendement` | NUMERIC(10,4) |  | Rendement de la période (ratio) |
| `taux_reussite` | NUMERIC(5,4) |  | Part des positions gagnantes |
| `profit_factor` | NUMERIC(10,4) |  | Gains bruts / pertes brutes |
| `drawdown_max` | NUMERIC(10,4) |  | Baisse maximale depuis un sommet d'équité |
| `account_id` | UUID | NN<br>UQ (account_id, periode)<br>FK → `trading_accounts` | Compte |

## `price_bars`

Bougies de prix communes à tous, agrégées de M1 à MN (PRX-04). Hypertable TimescaleDB.

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | BIGSERIAL | PK (id, ts) | Identifiant |
| `symbole` | VARCHAR(20) | NN<br>UQ (symbole, unite_temps, ts) | Instrument |
| `unite_temps` | VARCHAR(3) | NN<br>UQ (symbole, unite_temps, ts)<br>valeurs : M1,M5,M15,M30,H1,H4,D1,W1,MN | M1 à MN |
| `ts` | TIMESTAMPTZ | PK (id, ts)<br>NN<br>UQ (symbole, unite_temps, ts) | Début de la bougie |
| `ouverture` | NUMERIC(18,5) | NN | Prix d'ouverture |
| `haut` | NUMERIC(18,5) | NN | Plus haut |
| `bas` | NUMERIC(18,5) | NN | Plus bas |
| `cloture` | NUMERIC(18,5) | NN | Prix de clôture |
| `volume` | NUMERIC(18,2) | NN<br>défaut 0 | Volume échangé |

## `provider_profiles`

Profil public d'un compte fournisseur, visible dans le catalogue (CPY-01).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `description` | TEXT |  | Stratégie décrite par le fournisseur |
| `actif_depuis` | DATE | NN<br>défaut current_date | Ancienneté affichée |
| `nb_copieurs` | INTEGER | NN<br>défaut 0 | Nombre de copies actives |
| `visible` | BOOLEAN | NN<br>défaut true | Faux si le profil est masqué ou retiré |
| `account_id` | UUID | NN<br>UQ<br>FK → `trading_accounts` | Compte publié (un profil par compte) |

## `copy_subscriptions`

Copie d'un fournisseur par un compte copieur (CPY-02 à CPY-05).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `mode` | VARCHAR(20) | NN<br>valeurs : proportional, fixed_lot | proportional ou fixed_lot, comme l'OpenAPI |
| `valeur` | NUMERIC(18,4) | NN | Ratio ou lot fixe selon le mode |
| `stop_loss_pct` | NUMERIC(5,2) | valeur > 0 | Stop Loss appliqué aux positions copiées, en % |
| `take_profit_pct` | NUMERIC(5,2) | valeur > 0 | Take Profit appliqué aux positions copiées, en % |
| `perte_max` | NUMERIC(18,2) |  | Perte au-delà de laquelle la copie s'arrête |
| `statut` | VARCHAR(20) | NN<br>défaut 'configured'<br>valeurs : configured, active, restarting, stopped_by_system, stopped | États du diagramme d'états-transitions |
| `source_account_id` | UUID | NN<br>FK → `trading_accounts` | Compte du fournisseur |
| `copier_account_id` | UUID | NN<br>FK → `trading_accounts` | Compte du copieur |

## `copy_executions`

Trace de chaque ordre répliqué ou refusé, avec sa latence (cible < 1 s).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `ticket_source` | BIGINT | NN<br>UQ (subscription_id, ticket_source) | Ticket de l'ordre du fournisseur |
| `ticket_copie` | BIGINT |  | Ticket de l'ordre copié, vide si refusé |
| `volume` | NUMERIC(12,2) | NN | Volume calculé pour le copieur |
| `latence_ms` | INTEGER |  | Délai entre l'ordre source et l'ordre copié |
| `statut` | VARCHAR(10) | NN<br>valeurs : execute, refuse | execute ou refuse |
| `motif_refus` | VARCHAR(64) |  | Code métier du refus, ex. INSUFFICIENT_MARGIN |
| `cle_idempotence` | VARCHAR(64) | NN<br>UQ | Clé envoyée au pont MT5 pour l'ordre copié |
| `subscription_id` | UUID | NN<br>UQ (subscription_id, ticket_source)<br>FK → `copy_subscriptions` | Copie concernée |

## `bots`

Catalogue interne des bots (BOT-01).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `nom` | VARCHAR(100) | NN<br>UQ (nom, version) | Nom du bot |
| `description` | TEXT |  | Stratégie et risques |
| `version` | VARCHAR(20) | NN<br>UQ (nom, version) | Version de la stratégie |
| `schema_parametres` | JSONB | NN | Schéma JSON des paramètres réglables |

## `bot_instances`

Bot activé par un trader sur un de ses comptes (BOT-02 à BOT-04).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `parametres` | JSONB | NN | Paramètres choisis, validés par le schéma du bot |
| `perte_max_jour` | NUMERIC(18,2) | NN | Perte journalière qui arrête le bot |
| `statut` | VARCHAR(20) | NN<br>défaut 'configured'<br>valeurs : configured, active, restarting, stopped_by_system, stopped | États du diagramme d'états-transitions |
| `redemarrages` | INTEGER | NN<br>défaut 0 | Compteur de relances ; 3 plantages en 10 min arrêtent le bot (DEV-BOT-01) |
| `bot_id` | UUID | NN<br>FK → `bots` | Bot du catalogue |
| `account_id` | UUID | NN<br>FK → `trading_accounts` | Compte piloté |

## `bot_logs`

Journal de chaque instance : signaux, ordres, résultats (BOT-05).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `ts` | TIMESTAMPTZ | NN<br>défaut now() | Horodatage |
| `niveau` | VARCHAR(10) | NN<br>valeurs : info, warn, error | info, warn ou error |
| `signal` | VARCHAR(20) |  | Signal calculé (achat, vente, rien) |
| `ordre` | JSONB |  | Ordre envoyé, au format JSON |
| `resultat` | VARCHAR(64) |  | Résultat ou code de refus |
| `cle_idempotence` | VARCHAR(64) |  | Clé de l'ordre envoyé par le bot |
| `bot_instance_id` | UUID | NN<br>FK → `bot_instances` | Instance concernée |

## `notifications`

Notifications in-app et e-mail (NOT-01).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `type` | VARCHAR(40) | NN | Type de l'OpenAPI : order_filled, margin_call, copy_stopped… |
| `canal` | VARCHAR(10) | NN<br>valeurs : in_app, email | in_app ou email |
| `contenu` | TEXT | NN | Texte affiché |
| `lu` | BOOLEAN | NN<br>défaut false | Vrai une fois lue |
| `created_at` | TIMESTAMPTZ | NN<br>défaut now() | Date d'envoi |
| `user_id` | UUID | NN<br>FK → `users` | Destinataire |
| `subscription_id` | UUID | FK → `copy_subscriptions` | Copie concernée, le cas échéant |
| `bot_instance_id` | UUID | FK → `bot_instances` | Bot concerné, le cas échéant |

## `audit_log`

Journal des actions sensibles, en ajout seul (DEV-BO-01, DEV-REG-02). Conservé 30 jours en démo, 5 ans «complet».

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `action` | VARCHAR(64) | NN | Action, ex. suspendre_utilisateur |
| `cible` | VARCHAR(128) | NN | Type et identifiant de la cible |
| `avant` | JSONB |  | État avant l'action |
| `apres` | JSONB |  | État après l'action |
| `ip` | VARCHAR(45) |  | Adresse IP de l'acteur |
| `ts` | TIMESTAMPTZ | NN<br>défaut now() | Horodatage |
| `acteur_id` | UUID | FK → `users` | Auteur ; vide si son compte a été supprimé |

## `kyc_verifications` «complet»

Vérification d'identité par le prestataire KYC (KYC-01 à 03).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `prestataire` | VARCHAR(64) | NN | Nom du prestataire |
| `statut` | VARCHAR(20) | NN<br>valeurs : en_attente, valide, refuse | en_attente, valide ou refuse |
| `niveau_risque` | VARCHAR(10) | valeurs : faible, moyen, eleve | Niveau de risque anti-blanchiment |
| `sanctions_ppe` | BOOLEAN | NN<br>défaut false | Résultat du filtrage sanctions et personnes politiquement exposées |
| `verifie_le` | TIMESTAMPTZ |  | Date de la vérification |
| `user_id` | UUID | NN<br>FK → `users` | Utilisateur |

## `suitability_answers` «complet»

Questionnaire d'adéquation avant un compte réel.

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `reponses` | JSONB | NN | Réponses au format JSON |
| `score` | INTEGER | NN | Score obtenu |
| `repondu_le` | TIMESTAMPTZ | NN<br>défaut now() | Date |
| `user_id` | UUID | NN<br>FK → `users` | Utilisateur |

## `payment_methods` «complet»

Moyen de paiement enregistré ; seule la référence du prestataire est stockée.

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `type` | VARCHAR(10) | NN<br>valeurs : carte, virement | carte ou virement |
| `titulaire` | VARCHAR(255) | NN | Nom du titulaire, comparé à celui du client |
| `derniers4` | CHAR(4) |  | 4 derniers chiffres, pour l'affichage |
| `jeton_prestataire` | VARCHAR(255) | NN | Jeton du prestataire de paiement |
| `verifie` | BOOLEAN | NN<br>défaut false | Vrai si le titulaire correspond |
| `user_id` | UUID | NN<br>FK → `users` | Utilisateur |

## `transactions` «complet»

Dépôts et retraits (S6).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `type` | VARCHAR(10) | NN<br>valeurs : depot, retrait | depot ou retrait |
| `montant` | NUMERIC(18,2) | NN | Montant |
| `devise` | CHAR(3) | NN | Devise |
| `statut` | VARCHAR(20) | NN<br>valeurs : en_attente, a_valider, valide, confirme, refuse | en_attente, a_valider, valide, confirme ou refuse |
| `ref_prestataire` | VARCHAR(128) | UQ | Référence du prestataire, unique (anti-doublon des webhooks) |
| `created_at` | TIMESTAMPTZ | NN<br>défaut now() | Date de la demande |
| `account_id` | UUID | NN<br>FK → `trading_accounts` | Compte crédité ou débité |
| `payment_method_id` | UUID | NN<br>FK → `payment_methods` | Moyen de paiement utilisé |

## `copy_mandates` «complet»

Mandat de copie signé avant une copie sur compte réel (CPY-07).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `version` | VARCHAR(20) | NN | Version du mandat signé |
| `signe_le` | TIMESTAMPTZ | NN | Date de signature |
| `preuve_signature` | VARCHAR(255) | NN | Preuve de signature électronique |
| `revoque_le` | TIMESTAMPTZ |  | Date de révocation |
| `subscription_id` | UUID | NN<br>UQ<br>FK → `copy_subscriptions` | Copie encadrée |
| `user_id` | UUID | NN<br>FK → `users` | Signataire |

## `commissions` «complet»

Commission mensuelle du fournisseur, calculée sur high-water mark (CPY-04, CPY-06).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `periode` | VARCHAR(7) | NN<br>UQ (subscription_id, periode) | Mois au format AAAA-MM |
| `high_water_mark` | NUMERIC(18,2) | NN | Plus haut d'équité déjà commissionné |
| `taux` | NUMERIC(5,4) | NN | Taux de commission |
| `montant` | NUMERIC(18,2) | NN<br>défaut 0 | Montant dû |
| `statut` | VARCHAR(10) | NN<br>valeurs : simulee, due, versee | simulee en démo, due ou versee |
| `transaction_id` | UUID | UQ<br>FK → `transactions` | Transaction qui verse la commission |
| `subscription_id` | UUID | NN<br>UQ (subscription_id, periode)<br>FK → `copy_subscriptions` | Copie concernée |

## `risk_limits` «complet»

Limites de risque d'un compte réel (DEV-RSK-01).

| Colonne | Type | Contraintes | Description |
| --- | --- | --- | --- |
| `id` | UUID | PK | Identifiant |
| `exposition_max` | NUMERIC(18,2) |  | Exposition maximale autorisée |
| `limites_symbole` | JSONB |  | Limites par symbole, au format JSON |
| `bloque` | BOOLEAN | NN<br>défaut false | Vrai si le compte est bloqué |
| `motif` | VARCHAR(255) |  | Motif du blocage |
| `account_id` | UUID | NN<br>UQ<br>FK → `trading_accounts` | Compte |
