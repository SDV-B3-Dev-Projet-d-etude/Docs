# Diagramme de classes — Plateforme de trading (produit complet)

Les classes marquées « complet », les attributs/relations associés et les liens en pointillés n'existent que dans le produit complet.

Ce **diagramme de classes** distingue le socle fonctionnel du **produit complet**, en intégrant les clés d'**idempotence** (`idempotencyKey`), les seuils **SL/TP**, le typage des **rôles** (`RoleCompte`), les contrôles **KYC / mandat / limites de risque** (`RiskLimit`) et le calcul mensuel des **commissions** (`Commission`) alignés sur les ressources exposées par l'API.

```mermaid
classDiagram
  direction LR

  class User {
    -UUID id
    -String keycloakId
    -String email
    -String statut
    -String statutKyc
    -Date createdAt
    +ouvrirCompte(type) TradingAccount
    +supprimer() void
  }
  class TradingAccount {
    -long mt5Login
    -TypeCompte type
    -String groupe
    -String devise
    -decimal soldeInitial
    -RoleCompte role
    -boolean piloteParBot
    +passerOrdre(ordre, idempotencyKey) Deal
    +reinitialiser() void
    +getStats(periode) AccountStats
  }
  class Deal {
    -long ticket
    -String symbole
    -String sens
    -decimal volume
    -decimal profit
    -String origine
    -String idempotencyKey
  }
  class AccountSnapshot {
    -DateTime ts
    -decimal solde
    -decimal equite
    -decimal marge
    -decimal margeLibre
  }
  class AccountStats {
    -String periode
    -decimal rendement
    -decimal tauxReussite
    -decimal profitFactor
    -decimal drawdownMax
    +calculer() void
  }
  class PriceBar {
    -String symbole
    -String uniteTemps
    -DateTime ts
    -decimal ouverture
    -decimal haut
    -decimal bas
    -decimal cloture
  }
  class ProviderProfile {
    -String description
    -Date actifDepuis
    -int nbCopieurs
    -boolean visible
    +publier() void
  }
  class CopySubscription {
    -String mode
    -decimal valeur
    -decimal stopLossPct
    -decimal takeProfitPct
    -decimal perteMax
    -StatutAutomatisation statut
    +activer() void
    +arreter(cloturer) void
    +repliquer(deal) CopyExecution
  }
  class CopyExecution {
    -long ticketSource
    -long ticketCopie
    -decimal volume
    -int latenceMs
    -String statut
    -String idempotencyKey
  }
  class Bot {
    -String nom
    -String description
    -String version
    -JSON schemaParametres
  }
  class BotInstance {
    -JSON parametres
    -decimal perteMaxJour
    -StatutAutomatisation statut
    -int redemarrages
    +demarrer() void
    +arreter() void
    +calculerSignal(prix) Signal
  }
  class BotLog {
    -DateTime ts
    -String niveau
    -String signal
    -JSON ordre
    -String resultat
    -String idempotencyKey
  }
  class Notification {
    -String type
    -String canal
    -boolean lu
    -DateTime createdAt
    +envoyer() void
  }
  class KycVerification {
    <<complet>>
    -String prestataire
    -String statut
    -String niveauRisque
    -boolean sanctionsPpe
    -Date verifieLe
  }
  class SuitabilityAnswer {
    <<complet>>
    -JSON reponses
    -int score
    -Date reponduLe
  }
  class CopyMandate {
    <<complet>>
    -String version
    -Date signeLe
    -String preuveSignature
    -Date revoqueLe
    +revoquer() void
  }
  class Transaction {
    <<complet>>
    -String type
    -decimal montant
    -String devise
    -String statut
    -String refPrestataire
  }
  class PaymentMethod {
    <<complet>>
    -String type
    -String titulaire
    -String derniers4
    -String jetonPrestataire
    -boolean verifie
  }
  class RiskLimit {
    <<complet>>
    -decimal expositionMax
    -JSON limitesSymbole
    -boolean bloque
    +verifier(ordre) boolean
  }
  class Commission {
    <<complet>>
    -String periode
    -decimal highWaterMark
    -decimal taux
    -decimal montant
    -String statut
    +calculer() decimal
  }
  class StatutAutomatisation {
    <<enumeration>>
    CONFIGUREE
    ACTIVE
    EN_REDEMARRAGE
    ARRETEE_SYSTEME
    ARRETEE
  }
  class TypeCompte {
    <<enumeration>>
    DEMO
    REEL
  }
  class RoleCompte {
    <<enumeration>>
    STANDARD
    COPIEUR
    FOURNISSEUR
  }

  User "1" --> "0..*" TradingAccount : possède
  User "1" --> "0..*" Notification : reçoit
  TradingAccount "1" *-- "0..*" Deal
  TradingAccount "1" *-- "0..*" AccountSnapshot
  TradingAccount "1" *-- "0..*" AccountStats
  TradingAccount "1" -- "0..1" ProviderProfile
  TradingAccount "1" -- "0..*" CopySubscription : source
  TradingAccount "1" -- "0..*" CopySubscription : copieur
  CopySubscription "1" *-- "0..*" CopyExecution
  TradingAccount "1" -- "0..*" BotInstance : pilote
  Bot "1" -- "0..*" BotInstance : instancié en
  BotInstance "1" *-- "0..*" BotLog
  BotInstance "0..*" --> "0..*" PriceBar : analyse
  Notification "0..*" --> "0..1" CopySubscription : concerne copie
  Notification "0..*" --> "0..1" BotInstance : concerne bot

  User "1" .. "0..*" KycVerification
  User "1" .. "0..*" SuitabilityAnswer
  User "1" .. "0..*" PaymentMethod
  TradingAccount "1" .. "0..*" Transaction
  Transaction "0..*" .. "1" PaymentMethod
  CopySubscription "1" .. "0..*" CopyMandate
  CopySubscription "1" .. "0..*" Commission
  Commission "0..1" .. "0..1" Transaction
  TradingAccount "1" .. "0..1" RiskLimit

  CopySubscription ..> StatutAutomatisation
  BotInstance ..> StatutAutomatisation
  TradingAccount ..> TypeCompte
  TradingAccount ..> RoleCompte
```
