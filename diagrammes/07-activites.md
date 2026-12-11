# Diagramme d'activités — Copy trading et bot de trading

- Produit complet : KYC et mandat (copie) ou avertissement de risque (bot). V1 démo : paramètres et solde fictif.
- Commission (copie) versée chaque mois en produit complet ; simulée en V1 démo.

```mermaid
flowchart TD
  subgraph TR["Trader copieur"]
    DEBUT((Début))
    CHOISIR["Choisir un fournisseur à copier ou un bot"]
    REGLER["Régler montant ou lot, SL/TP, perte maximale"]
    CORRIGER["Corriger le dossier"]
    VOIR["Voir la position, le P&L ou le refus"]
    CONT{Continuer ?}
  end

  subgraph PL["Plateforme (services)"]
    VERIF["Vérifier paramètres, solde, KYC, mandat"]
    CONF{Dossier conforme ?}
    ACTIVER["Activer la copie ou le bot"]
    ATTENDRE["Attendre un déclencheur"]
    MODE{Mode ?}
    SIGNAL["Calculer le signal du bot sur le prix"]
    FUSION{ }
    VOLUME["Calculer le volume de l'ordre"]
    PERTE{Perte max atteinte ?}
    BLOQUER["Bloquer l'ordre"]
    ENREG["Enregistrer le résultat et la piste d'audit"]
    ARRET["Arrêter, notifier, calculer la commission"]
    FIN(((Fin)))
  end

  subgraph MT["Serveur MT5"]
    EXECF["Exécuter et transmettre l'ordre du fournisseur"]
    EXEC["Exécuter ou refuser l'ordre"]
  end

  subgraph FO["Fournisseur de stratégie"]
    POS["Ouvrir, modifier ou fermer une position"]
  end

  DEBUT --> CHOISIR --> REGLER --> VERIF --> CONF
  CONF -- non --> CORRIGER --> REGLER
  CONF -- oui --> ACTIVER --> ATTENDRE --> MODE
  MODE -- copie --> POS --> EXECF --> FUSION
  MODE -- bot --> SIGNAL --> FUSION
  FUSION --> VOLUME --> PERTE
  PERTE -- oui --> BLOQUER --> ARRET
  PERTE -- non --> EXEC --> ENREG --> VOIR --> CONT
  CONT -- oui --> ATTENDRE
  CONT -- non --> ARRET --> FIN

  classDef act fill:#7FD0F5,stroke:#000,color:#000
  classDef dec fill:#FFFFFF,stroke:#000,color:#000
  class CHOISIR,REGLER,CORRIGER,VOIR,VERIF,ACTIVER,ATTENDRE,SIGNAL,VOLUME,BLOQUER,ENREG,ARRET,EXECF,EXEC,POS act
  class CONT,CONF,MODE,FUSION,PERTE dec
```
