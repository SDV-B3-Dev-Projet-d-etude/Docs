# Cas d'utilisation détaillé — Publier son profil de fournisseur

- CPY-01 : profil public avec performance, drawdown max, ancienneté, nombre de copieurs. ANA-05 : mêmes calculs que l'analyse de compte.
- Blanc en pointillés «complet» : produit complet. V1 démo : commission calculée mais jamais versée (CPY-06).
- Le fournisseur n'arrête pas les copies une par une : c'est le copieur qui arrête sa copie (CPY-05). Retirer son profil arrête toutes les copies en cours.

```mermaid
flowchart LR
  F["👤 Fournisseur (trader)"]
  C["👤 Trader copieur"]
  KC["⚙️ Keycloak «système»"]

  subgraph P["Plateforme de trading — Profil fournisseur"]
    PUB(["Publier son profil de fournisseur (CPY-01)"])
    AUTH(["S'authentifier (TOTP)"])
    COMPTE(["Choisir le compte à publier"])
    ROLE(["Activer le rôle fournisseur (DEV-AUTH-02)"])
    DESC(["Rédiger la description de la stratégie"])
    STATS(["Calculer les statistiques du profil (ANA-05)"])
    CATA(["Afficher le profil dans le catalogue"])
    BADGE(["Afficher le badge « bot » (BOT-05)"])
    COMM(["«complet» Définir le taux de commission (CPY-04)"])
    REGLES(["«complet» Accepter les règles d'information sur les performances"])
    RETIRER(["Masquer ou retirer son profil"])
    STOP(["Arrêter les copies en cours"])
    NOTIF(["Notifier les copieurs (NOT-01)"])
    VOIR(["Consulter le catalogue des fournisseurs"])
  end

  F --- PUB
  F --- RETIRER
  C --- VOIR
  NOTIF --- C
  AUTH --- KC
  ROLE --- KC

  PUB -.->|«include»| AUTH
  PUB -.->|«include»| COMPTE
  PUB -.->|«include»| ROLE
  PUB -.->|«include»| DESC
  PUB -.->|«include»| STATS
  PUB -.->|«include»| CATA
  BADGE -.->|«extend» compte piloté par un bot| CATA
  COMM -.->|«extend» compte réel| PUB
  REGLES -.->|«extend» compte réel| PUB
  RETIRER -.->|«include»| STOP
  RETIRER -.->|«include»| NOTIF
  VOIR -.->|«include»| CATA

  classDef uc fill:#7FD0F5,stroke:#000,color:#000
  classDef complet fill:#FFFFFF,stroke:#000,stroke-dasharray:5 5,color:#000
  classDef actor fill:#FFFFFF,stroke:#FFFFFF,color:#000
  class PUB,AUTH,COMPTE,ROLE,DESC,STATS,CATA,BADGE,RETIRER,STOP,NOTIF,VOIR uc
  class COMM,REGLES complet
  class F,C,KC actor
```
