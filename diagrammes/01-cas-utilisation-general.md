# Diagramme de cas d'utilisation — Plateforme de trading

Bleu : V1 démo et produit complet · blanc en pointillés : produit complet uniquement (comptes réels).

```mermaid
flowchart LR
  V["👤 Visiteur"]
  T["👤 Trader"]
  F["👤 Fournisseur"]
  A["👤 Administrateur"]
  CO["👤 Conformité"]

  subgraph P["Plateforme de trading"]
    direction TB
    UC1(["S'inscrire et se connecter (TOTP)"])
    UC2(["Créer ou réinitialiser un compte démo"])
    UC3(["Passer et gérer des ordres"])
    UC4(["Analyser l'état de ses comptes"])
    UC5(["Copier un fournisseur de stratégie"])
    UC6(["Activer et suivre un bot de trading"])
    UC7(["Publier son profil de fournisseur"])
    UC8(["Gérer symboles, spreads et leviers"])
    UC9(["Suspendre un compte, une copie ou un bot"])
    UC10(["«complet» Vérifier son identité (KYC)"])
    UC11(["«complet» Déposer et retirer des fonds"])
    UC12(["«complet» Signer le mandat de copie"])
    UC13(["«complet» Percevoir sa commission"])
    UC14(["«complet» Valider KYC, retraits et alertes AML"])
  end

  KC["⚙️ Keycloak «système»"]
  MT5["⚙️ Serveur MT5 «système»"]
  KYC["⚙️ Prestataire KYC «système»"]
  PAY["⚙️ Prestataire de paiement «système»"]

  F -- hérite de --> T

  V --- UC1
  T --- UC2
  T --- UC3
  T --- UC4
  T --- UC5
  T --- UC6
  T --- UC10
  T --- UC11
  T --- UC12
  F --- UC7
  F --- UC13
  A --- UC8
  A --- UC9
  CO --- UC14

  UC1 --- KC
  UC2 --- MT5
  UC3 --- MT5
  UC4 --- MT5
  UC5 --- MT5
  UC6 --- MT5
  UC8 --- MT5
  UC10 --- KYC
  UC14 --- KYC
  UC11 --- PAY
  UC13 --- PAY

  classDef uc fill:#7FD0F5,stroke:#000,color:#000
  classDef complet fill:#FFFFFF,stroke:#000,stroke-dasharray:5 5,color:#000
  classDef actor fill:#FFFFFF,stroke:#FFFFFF,color:#000
  class UC1,UC2,UC3,UC4,UC5,UC6,UC7,UC8,UC9 uc
  class UC10,UC11,UC12,UC13,UC14 complet
  class V,T,F,A,CO,KC,MT5,KYC,PAY actor
```
