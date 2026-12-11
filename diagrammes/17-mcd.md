# MCD — Plateforme de trading (Merise, produit complet)

Modèle conceptuel tiré du [MLD](11-mld.md) : il montre les entités, leurs propriétés et les associations, sans les clés étrangères, qui n'apparaissent qu'au passage au MLD. L'identifiant de chaque entité est sa première propriété, marquée PK.

- Traits pleins : V1 démo. Pointillés : produit complet.
- Mermaid ne dessine pas les ovales des associations Merise : le nom de l'association est écrit sur le lien, et le tableau sous le diagramme donne les cardinalités Merise (min,max), lues depuis l'entité.

```mermaid
erDiagram
  UTILISATEUR {
    uuid id PK
    string email
    string statut
  }
  COMPTE_TRADING {
    uuid id PK
    int login_mt5
    string nom
    string type
    string groupe
    decimal solde_initial
    string statut
  }
  OPERATION {
    uuid id PK
    int ticket
    string symbole
    string sens
    decimal volume
    decimal profit
    string origine
  }
  INSTANTANE {
    uuid id PK
    datetime horodatage
    decimal solde
    decimal equite
    decimal marge
  }
  STATISTIQUE {
    uuid id PK
    string periode
    decimal rendement
    decimal taux_reussite
    decimal profit_factor
    decimal drawdown_max
  }
  BOUGIE {
    int id PK
    string symbole
    string unite_temps
    datetime debut
    decimal ouverture
    decimal cloture
  }
  PROFIL_FOURNISSEUR {
    uuid id PK
    string description
    date actif_depuis
    boolean visible
  }
  COPIE {
    uuid id PK
    string mode
    decimal valeur
    decimal perte_max
    string statut
  }
  REPLICATION {
    uuid id PK
    int ticket_source
    int ticket_copie
    int latence_ms
    string statut
  }
  BOT {
    uuid id PK
    string nom
    string version
    json schema_parametres
  }
  INSTANCE_BOT {
    uuid id PK
    json parametres
    decimal perte_max_jour
    string statut
  }
  JOURNAL_BOT {
    uuid id PK
    datetime horodatage
    string signal
    string resultat
  }
  NOTIFICATION {
    uuid id PK
    string type
    string canal
    boolean lu
  }
  ACTION_AUDITEE {
    uuid id PK
    string action
    string cible
    datetime horodatage
  }
  VERIFICATION_KYC {
    uuid id PK
    string statut
    boolean sanctions_ppe
  }
  QUESTIONNAIRE {
    uuid id PK
    int score
  }
  MOYEN_PAIEMENT {
    uuid id PK
    string type
    string titulaire
    boolean verifie
  }
  TRANSACTION {
    uuid id PK
    string type
    decimal montant
    string statut
  }
  MANDAT {
    uuid id PK
    string version
    datetime signe_le
  }
  COMMISSION {
    uuid id PK
    string periode
    decimal high_water_mark
    decimal montant
  }
  LIMITE_RISQUE {
    uuid id PK
    decimal exposition_max
    boolean bloque
  }

  UTILISATEUR ||--o{ COMPTE_TRADING : posseder
  UTILISATEUR ||--o{ NOTIFICATION : recevoir
  UTILISATEUR |o--o{ ACTION_AUDITEE : effectuer
  COMPTE_TRADING ||--o{ OPERATION : enregistrer
  COMPTE_TRADING ||--o{ INSTANTANE : photographier
  COMPTE_TRADING ||--o{ STATISTIQUE : mesurer
  COMPTE_TRADING ||--o| PROFIL_FOURNISSEUR : publier
  COMPTE_TRADING ||--o{ COPIE : etre_copie
  COMPTE_TRADING ||--o{ COPIE : copier
  COPIE ||--o{ REPLICATION : produire
  BOT ||--o{ INSTANCE_BOT : instancier
  COMPTE_TRADING ||--o{ INSTANCE_BOT : piloter
  INSTANCE_BOT ||--o{ JOURNAL_BOT : journaliser

  UTILISATEUR ||..o{ VERIFICATION_KYC : verifier
  UTILISATEUR ||..o{ QUESTIONNAIRE : repondre
  UTILISATEUR ||..o{ MOYEN_PAIEMENT : enregistrer
  COMPTE_TRADING ||..o{ TRANSACTION : mouvementer
  MOYEN_PAIEMENT ||..o{ TRANSACTION : utiliser
  COPIE ||..o| MANDAT : encadrer
  UTILISATEUR ||..o{ MANDAT : signer
  COPIE ||..o{ COMMISSION : generer
  COMPTE_TRADING ||..o| LIMITE_RISQUE : limiter
```

## Associations et cardinalités Merise

| Association | Entité A (card.) | Entité B (card.) | Lecture |
| --- | --- | --- | --- |
| posséder | UTILISATEUR (0,n) | COMPTE_TRADING (1,1) | Un utilisateur a de 0 à 5 comptes démo ; un compte a un seul propriétaire |
| recevoir | UTILISATEUR (0,n) | NOTIFICATION (1,1) | |
| effectuer | UTILISATEUR (0,n) | ACTION_AUDITEE (0,1) | 0 si l'auteur a supprimé son compte (RGPD) |
| enregistrer | COMPTE_TRADING (0,n) | OPERATION (1,1) | |
| photographier | COMPTE_TRADING (0,n) | INSTANTANE (1,1) | Un instantané par minute |
| mesurer | COMPTE_TRADING (0,n) | STATISTIQUE (1,1) | Une ligne par période |
| publier | COMPTE_TRADING (0,1) | PROFIL_FOURNISSEUR (1,1) | |
| être copié | COMPTE_TRADING (0,n) | COPIE (1,1) | Compte du fournisseur |
| copier | COMPTE_TRADING (0,n) | COPIE (1,1) | Compte du copieur |
| produire | COPIE (0,n) | REPLICATION (1,1) | |
| instancier | BOT (0,n) | INSTANCE_BOT (1,1) | |
| piloter | COMPTE_TRADING (0,n) | INSTANCE_BOT (1,1) | |
| journaliser | INSTANCE_BOT (0,n) | JOURNAL_BOT (1,1) | |
| vérifier «complet» | UTILISATEUR (0,n) | VERIFICATION_KYC (1,1) | |
| répondre «complet» | UTILISATEUR (0,n) | QUESTIONNAIRE (1,1) | |
| enregistrer «complet» | UTILISATEUR (0,n) | MOYEN_PAIEMENT (1,1) | |
| mouvementer «complet» | COMPTE_TRADING (0,n) | TRANSACTION (1,1) | |
| utiliser «complet» | MOYEN_PAIEMENT (0,n) | TRANSACTION (1,1) | |
| encadrer «complet» | COPIE (0,1) | MANDAT (1,1) | |
| signer «complet» | UTILISATEUR (0,n) | MANDAT (1,1) | |
| générer «complet» | COPIE (0,n) | COMMISSION (1,1) | Une commission par mois |
| limiter «complet» | COMPTE_TRADING (0,1) | LIMITE_RISQUE (1,1) | |

BOUGIE n'a aucune association : les prix sont communs à tous les utilisateurs.

Passage au MLD : chaque association (0,n)–(1,1) devient une clé étrangère dans la table côté (1,1) ; les associations (0,1)–(1,1) donnent une clé étrangère unique (`provider_profiles.account_id`, `copy_mandates.subscription_id`, `risk_limits.account_id`).
