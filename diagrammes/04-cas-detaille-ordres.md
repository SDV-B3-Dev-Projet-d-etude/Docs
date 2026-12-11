# Cas d'utilisation détaillé — Passer et gérer des ordres

- TRD-03 : marge utilisée, marge libre, niveau de marge et P&L recalculés à chaque tick et poussés par WebSocket.
- Blanc en pointillés «complet» : produit complet (limites d'exposition, leviers ESMA, stop-out à 50 %, protection contre le solde négatif).

```mermaid
flowchart LR
  T["👤 Trader"]
  MT5["⚙️ Serveur MT5 «système»"]
  KC["⚙️ Keycloak «système»"]

  subgraph P["Plateforme de trading — Trading"]
    MAIN(["Passer et gérer des ordres"])
    AUTH(["S'authentifier (TOTP)"])
    CHOIX(["Choisir le compte et le symbole"])
    PRIX(["Consulter le prix en temps réel (PRX-03)"])
    GRAPH(["Consulter le graphique et les indicateurs (TRD-06)"])
    ORDRE(["Passer un ordre marché, limite ou stop (TRD-01)"])
    SLTP(["Ajouter un SL / TP (TRD-01)"])
    TRAIL(["Ajouter un trailing stop (TRD-01, P3)"])
    MARGE(["Vérifier la marge disponible (TRD-03)"])
    ENVOI(["Envoyer l'ordre à MT5 avec clé d'idempotence (DEV-TRD-01, DEV-TRD-02)"])
    REFUS(["Refuser l'ordre (PRX-08)"])
    RISK(["«complet» Contrôler le risque avant envoi (DEV-RSK-01)"])
    SUIVI(["Suivre ses positions et son P&L (TRD-03)"])
    MODIF(["Modifier le SL / TP (TRD-02)"])
    CLOT(["Clôturer totalement ou partiellement (TRD-02)"])
    STOPOUT(["Déclencher appel de marge ou stop-out (TRD-04)"])
    NOTIF(["Notifier le trader (NOT-01)"])
  end

  T --- MAIN
  AUTH --- KC
  PRIX --- MT5
  ENVOI --- MT5
  STOPOUT --- MT5

  MAIN -.->|«include»| AUTH
  MAIN -.->|«include»| CHOIX
  MAIN -.->|«include»| PRIX
  MAIN -.->|«include»| ORDRE
  MAIN -.->|«include»| SUIVI
  GRAPH -.->|«extend»| MAIN

  ORDRE -.->|«include»| MARGE
  ORDRE -.->|«include»| ENVOI
  SLTP -.->|«extend»| ORDRE
  TRAIL -.->|«extend»| ORDRE
  REFUS -.->|«extend» marge insuffisante ou marché fermé| ORDRE
  RISK -.->|«extend» compte réel| ORDRE

  MODIF -.->|«extend»| SUIVI
  CLOT -.->|«extend»| SUIVI
  STOPOUT -.->|«extend» niveau de marge trop bas| SUIVI
  STOPOUT -.->|«include»| NOTIF
  CLOT -.->|«include»| ENVOI

  classDef uc fill:#7FD0F5,stroke:#000,color:#000
  classDef complet fill:#FFFFFF,stroke:#000,stroke-dasharray:5 5,color:#000
  classDef actor fill:#FFFFFF,stroke:#FFFFFF,color:#000
  class MAIN,AUTH,CHOIX,PRIX,GRAPH,ORDRE,SLTP,TRAIL,MARGE,ENVOI,REFUS,SUIVI,MODIF,CLOT,STOPOUT,NOTIF uc
  class RISK complet
  class T,MT5,KC actor
```
