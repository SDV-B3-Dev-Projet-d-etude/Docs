# Diagramme de classes — Plateforme de trading (produit complet)

Les classes marquées «complet» et les liens en pointillés n'existent que dans le produit complet.

Il intègre les ajouts de Lucas Molendi : clés d'idempotence (`cleIdempotence`) sur les opérations, les réplications et le journal des bots, seuils SL/TP en pourcentage sur la copie, rôle du compte typé (`RoleCompte`), date des notifications, lien entre une commission et la transaction qui la verse.

Les méthodes sont celles appelées dans les diagrammes de séquence S1 à S6. Le pont MT5 apparaît comme l'interface `Mt5Gateway` et ses implémentations (réalisation : pointillés et triangle vide). Les méthodes `deposer`, `demanderRetrait`, `confirmer`, `valider`, `crediter` et `debiter` ne servent que dans le produit complet (S6).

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
    +creerDepuisJeton(jeton)$ User
    +ouvrirCompte(type) TradingAccount
    +suspendre(motif) void
    +leverSuspension() void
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
    -boolean suspendu
    +passerOrdre(ordre, cleIdempotence) Deal
    +modifierPosition(ticket, sl, tp) void
    +cloturerPosition(ticket, volume) Deal
    +reinitialiser() void
    +suspendre(motif) void
    +leverSuspension() void
    +getStats(periode) AccountStats
    +deposer(montant, moyen) Transaction
    +demanderRetrait(montant, moyen) Transaction
  }
  class Deal {
    -long ticket
    -String symbole
    -String sens
    -decimal volume
    -decimal profit
    -String origine
    -String cleIdempotence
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
    +retirer() void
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
    +arreterParSysteme(motif) void
    +repliquer(deal) CopyExecution
  }
  class CopyExecution {
    -long ticketSource
    -long ticketCopie
    -decimal volume
    -int latenceMs
    -String statut
    -String cleIdempotence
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
    +arreterParSysteme(motif) void
    +calculerSignal(prix) Signal
    +journaliser(signal, ordre, resultat) BotLog
  }
  class BotLog {
    -DateTime ts
    -String niveau
    -String signal
    -JSON ordre
    -String resultat
    -String cleIdempotence
  }
  class Notification {
    -String type
    -String canal
    -boolean lu
    -DateTime createdAt
    +envoyer() void
  }
  class AuditLog {
    -String action
    -String cible
    -JSON avant
    -JSON apres
    -String ip
    -DateTime ts
    +tracer(acteur, action, cible, motif)$ AuditLog
  }
  class Mt5Gateway {
    <<interface>>
    +creerCompte(groupe, soldeInitial) IdentifiantsMt5
    +lireCompte(login) EtatCompte
    +envoyerOrdre(login, ordre, cleIdempotence) ResultatOrdre
    +modifierPosition(login, ticket, sl, tp) ResultatOrdre
    +cloturerPosition(login, ticket, volume) ResultatOrdre
    +desactiverTrading(login) void
    +reactiverTrading(login) void
    +crediter(login, montant) void
    +debiter(login, montant) void
  }
  class MetaApiGateway {
    -String jetonMetaApi
  }
  class ManagerApiGateway {
    -String serveurManager
  }
  class FauxMt5Gateway {
    -Map comptes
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
    +estValide() boolean
    +revoquer() void
  }
  class Transaction {
    <<complet>>
    -String type
    -decimal montant
    -String devise
    -String statut
    -String refPrestataire
    +confirmer(webhook) void
    +valider(responsable) void
  }
  class PaymentMethod {
    <<complet>>
    -String type
    -String titulaire
    -String derniers4
    -String jetonPrestataire
    -boolean verifie
    +verifier(titulaire) boolean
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
  Notification "0..*" --> "0..1" CopySubscription : concerne
  Notification "0..*" --> "0..1" BotInstance : concerne

  User "1" .. "0..*" KycVerification
  User "1" .. "0..*" SuitabilityAnswer
  User "1" .. "0..*" PaymentMethod
  TradingAccount "1" .. "0..*" Transaction
  Transaction "0..*" .. "1" PaymentMethod
  CopySubscription "1" .. "0..1" CopyMandate
  CopySubscription "1" .. "0..*" Commission
  Commission "0..1" .. "0..1" Transaction : versée par
  TradingAccount "1" .. "0..1" RiskLimit

  Mt5Gateway <|.. MetaApiGateway
  Mt5Gateway <|.. ManagerApiGateway
  Mt5Gateway <|.. FauxMt5Gateway
  TradingAccount ..> Mt5Gateway : utilise
  User "1" --> "0..*" AuditLog : acteur

  CopySubscription ..> StatutAutomatisation
  BotInstance ..> StatutAutomatisation
  TradingAccount ..> TypeCompte
  TradingAccount ..> RoleCompte
```
