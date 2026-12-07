# Cas d'utilisation détaillé — Analyser l'état de ses comptes

- ANA-02 : solde, équité, marge, positions, P&L ouvert et réalisé, mis à jour en temps réel.
- ANA-03 : courbe d'équité, rendement jour/semaine/mois, taux de réussite, gains et pertes moyens, profit factor, drawdown max, répartition par symbole.
- ANA-05 : mêmes calculs pour les profils fournisseurs et le suivi des bots.
- Blanc en pointillés «complet» : produit complet uniquement.

```mermaid
flowchart LR
  T["👤 Trader"]
  MT5["⚙️ Serveur MT5 «système»"]
  KC["⚙️ Keycloak «système»"]

  subgraph P["Plateforme de trading — Analyse de compte"]
    ANA(["Analyser l'état de ses comptes"])
    AUTH(["S'authentifier (TOTP)"])
    LISTE(["Voir la liste de ses comptes (ANA-01)"])
    DASH(["Consulter le tableau de bord temps réel (ANA-02)"])
    STATS(["Consulter les statistiques de performance (ANA-03)"])
    HISTO(["Consulter l'historique des opérations (CPT-03)"])
    COMP(["Comparer des comptes ou des périodes (ANA-04)"])
    EXPORT(["Exporter en CSV ou PDF (ANA-04, CPT-03)"])
    RELEVE(["«complet» Télécharger le relevé mensuel (DEV-REG-02)"])
    SNAP(["Enregistrer un instantané chaque minute (DEV-ANA-01)"])
    RECALC(["Recalculer les statistiques à chaque clôture (DEV-ANA-01)"])
  end

  T --- ANA
  AUTH --- KC
  DASH --- MT5
  SNAP --- MT5
  HISTO --- MT5

  ANA -.->|«include»| AUTH
  ANA -.->|«include»| LISTE
  ANA -.->|«include»| DASH
  ANA -.->|«include»| STATS
  COMP -.->|«extend»| STATS
  HISTO -.->|«extend»| ANA
  EXPORT -.->|«extend»| HISTO
  EXPORT -.->|«extend»| COMP
  RELEVE -.->|«extend» compte réel| ANA
  STATS -.->|«include»| SNAP
  STATS -.->|«include»| RECALC

  classDef uc fill:#7FD0F5,stroke:#000,color:#000
  classDef complet fill:#FFFFFF,stroke:#000,stroke-dasharray:5 5,color:#000
  classDef actor fill:#FFFFFF,stroke:#FFFFFF,color:#000
  class ANA,AUTH,LISTE,DASH,STATS,HISTO,COMP,EXPORT,SNAP,RECALC uc
  class RELEVE complet
  class T,MT5,KC actor
```
