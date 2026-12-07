# Cas d'utilisation détaillé — Suspendre un compte, une copie ou un bot

- Une copie ou un bot suspendu passe à l'état « Arrêtée par le système » (diagramme d'états-transitions).
- Blanc en pointillés «complet» : produit complet uniquement. Gestionnaire de risque : double validation ; audit conservé 5 ans (DEV-REG-02).

```mermaid
flowchart LR
  A["👤 Administrateur"]
  R["👤 Gestionnaire de risque (produit complet)"]
  T["👤 Trader"]
  MT5["⚙️ Serveur MT5 «système»"]
  KC["⚙️ Keycloak «système»"]

  subgraph P["Plateforme de trading — Back-office"]
    SUSP(["Suspendre un compte, une copie ou un bot (DEV-BO-01)"])
    SCOMPTE(["Suspendre un compte"])
    SCOPIE(["Suspendre une copie"])
    SBOT(["Suspendre un bot"])
    AUTH(["S'authentifier (TOTP) (AUTH-02)"])
    RECH(["Rechercher l'utilisateur, la copie ou le bot"])
    FICHE(["Consulter la fiche utilisateur (BO-01)"])
    MOTIF(["Saisir le motif de suspension"])
    AUDIT(["Tracer l'action dans le journal d'audit (DEV-BO-01)"])
    NOTIF(["Notifier le trader (NOT-01)"])
    BLOQ(["Bloquer le compte sur MT5"])
    CLOT(["Clôturer les positions ouvertes"])
    LEVER(["Lever la suspension"])
    DOUBLE(["«complet» Faire valider par un 2e responsable"])
  end

  A --- SUSP
  A --- LEVER
  R -.- SUSP
  R -.- DOUBLE
  NOTIF --- T
  AUTH --- KC
  BLOQ --- MT5
  CLOT --- MT5

  SCOMPTE -- spécialise --> SUSP
  SCOPIE -- spécialise --> SUSP
  SBOT -- spécialise --> SUSP

  SUSP -.->|«include»| AUTH
  SUSP -.->|«include»| RECH
  SUSP -.->|«include»| MOTIF
  SUSP -.->|«include»| AUDIT
  SUSP -.->|«include»| NOTIF
  FICHE -.->|«extend»| RECH
  SCOMPTE -.->|«include»| BLOQ
  CLOT -.->|«extend» choix de l'admin| SUSP
  DOUBLE -.->|«extend» compte réel| SUSP
  LEVER -.->|«include»| AUDIT

  classDef uc fill:#7FD0F5,stroke:#000,color:#000
  classDef complet fill:#FFFFFF,stroke:#000,stroke-dasharray:5 5,color:#000
  classDef actor fill:#FFFFFF,stroke:#FFFFFF,color:#000
  class SUSP,SCOMPTE,SCOPIE,SBOT,AUTH,RECH,FICHE,MOTIF,AUDIT,NOTIF,BLOQ,CLOT,LEVER uc
  class DOUBLE complet
  class A,R,T,MT5,KC actor
```
