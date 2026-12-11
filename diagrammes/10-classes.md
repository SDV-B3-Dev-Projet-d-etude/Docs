# Diagramme de classes — Plateforme de trading (produit complet)

Les classes marquées «complet» et les liens en pointillés n'existent que dans le produit complet.

**Convention de nommage** : classes, attributs, méthodes et énumérations sont en anglais, comme l'OpenAPI et le code. Les noms d'attributs reprennent ceux de l'OpenAPI quand ils existent (`initialBalance`, `botDriven`, `maxDailyLoss`…). Le [MLD](11-mld.md) suit la même règle en `snake_case`.

Les méthodes sont celles appelées dans les diagrammes de séquence S1 à S6. Le pont MT5 apparaît comme l'interface `Mt5Gateway` et ses implémentations (réalisation : pointillés et triangle vide). Les méthodes `deposit`, `requestWithdrawal`, `confirm`, `approve`, `credit` et `debit` ne servent que dans le produit complet (S6).

Règles portées par les méthodes :

- **Arrêt d'une copie ou d'un bot** : `stop(closePositions)` quand le trader arrête lui-même (état Arrêtée) ; `stopBySystem(reason)` pour tout arrêt automatique : perte maximale, suspension par un administrateur, profil fournisseur retiré, 3 plantages en 10 minutes (état Arrêtée par le système). Les deux classes `CopySubscription` et `BotInstance` ont les deux mêmes méthodes.
- **Modification d'une position** : `modifyPosition` renvoie un `OrderResult`, comme `Mt5Gateway.modifyPosition`, car MT5 peut refuser un SL ou un TP. Elle n'a pas de clé d'idempotence : appliquer deux fois les mêmes SL et TP donne le même résultat.
- **Mandats de copie** : une copie garde l'historique de ses mandats (0..*), mais un seul est actif à la fois, celui dont `revokedAt` est vide ; `isValid()` le vérifie et `revoke()` le clôt avant qu'un nouveau soit signé.
- **Double validation d'un retrait** : `Transaction.approve(approver)` est appelée deux fois, par deux responsables différents. Le premier appel remplit `firstApproverId` (statut `TO_APPROVE`), le second `secondApproverId` (statut `APPROVED`) ; le même responsable ne peut pas valider deux fois.

```mermaid
classDiagram
  direction LR

  class User {
    -UUID id
    -String keycloakId
    -String email
    -UserStatus status
    -String kycStatus
    -DateTime createdAt
    +createFromToken(token)$ User
    +openAccount(type) TradingAccount
    +suspend(reason) void
    +liftSuspension() void
    +delete() void
  }
  class TradingAccount {
    -UUID id
    -long mt5Login
    -String name
    -AccountType type
    -String group
    -String currency
    -decimal initialBalance
    -AccountRole role
    -boolean botDriven
    -AccountStatus status
    +placeOrder(order, idempotencyKey) Deal
    +modifyPosition(ticket, stopLoss, takeProfit) OrderResult
    +closePosition(ticket, volume) Deal
    +reset() void
    +suspend(reason) void
    +liftSuspension() void
    +getStats(period) AccountStats
    +deposit(amount, method) Transaction
    +requestWithdrawal(amount, method) Transaction
  }
  class Deal {
    -long mt5Ticket
    -String symbol
    -String side
    -decimal volume
    -decimal profit
    -String source
    -DateTime openedAt
    -DateTime closedAt
    -String idempotencyKey
  }
  class AccountSnapshot {
    -DateTime takenAt
    -decimal balance
    -decimal equity
    -decimal margin
    -decimal freeMargin
  }
  class AccountStats {
    -String period
    -decimal returnPercent
    -decimal winRate
    -decimal profitFactor
    -decimal maxDrawdown
    +compute() void
  }
  class PriceBar {
    -String symbol
    -String timeframe
    -DateTime startAt
    -decimal open
    -decimal high
    -decimal low
    -decimal close
    -decimal volume
  }
  class ProviderProfile {
    -String description
    -Date activeSince
    -int followers
    -boolean visible
    +publish() void
    +withdraw() void
  }
  class CopySubscription {
    -CopyMode mode
    -decimal ratio
    -decimal fixedLot
    -decimal stopLossPct
    -decimal takeProfitPct
    -decimal maxLoss
    -RunStatus status
    -String stopReason
    +activate() void
    +stop(closePositions) void
    +stopBySystem(reason) void
    +replicate(deal) CopyExecution
  }
  class CopyExecution {
    -long sourceTicket
    -long copyTicket
    -decimal volume
    -int latencyMs
    -String status
    -String rejectReason
    -String idempotencyKey
  }
  class Bot {
    -String name
    -String description
    -String version
    -JSON parameterSchema
  }
  class BotInstance {
    -JSON parameters
    -decimal maxDailyLoss
    -RunStatus status
    -int restarts
    -String stopReason
    +start() void
    +stop(closePositions) void
    +stopBySystem(reason) void
    +computeSignal(price) Signal
    +log(signal, order, result) BotLog
  }
  class BotLog {
    -DateTime loggedAt
    -String level
    -String signal
    -JSON order
    -String result
    -String idempotencyKey
  }
  class Notification {
    -String type
    -String channel
    -String body
    -boolean read
    -DateTime createdAt
    +send() void
  }
  class AuditLog {
    -String action
    -String targetType
    -String targetId
    -JSON before
    -JSON after
    -String sourceIp
    -DateTime loggedAt
    +record(actor, action, target, reason)$ AuditLog
  }
  class Mt5Gateway {
    <<interface>>
    +createAccount(group, initialBalance) Mt5Credentials
    +readAccount(login) AccountState
    +sendOrder(login, order, idempotencyKey) OrderResult
    +modifyPosition(login, ticket, stopLoss, takeProfit) OrderResult
    +closePosition(login, ticket, volume) OrderResult
    +disableTrading(login) void
    +enableTrading(login) void
    +credit(login, amount) void
    +debit(login, amount) void
  }
  class MetaApiGateway {
    -String metaApiToken
  }
  class ManagerApiGateway {
    -String managerServer
  }
  class FakeMt5Gateway {
    -Map accounts
  }
  class KycVerification {
    <<complet>>
    -String provider
    -String status
    -String riskLevel
    -boolean sanctionsPep
    -DateTime verifiedAt
  }
  class SuitabilityAnswer {
    <<complet>>
    -JSON answers
    -int score
    -DateTime answeredAt
  }
  class CopyMandate {
    <<complet>>
    -String version
    -DateTime signedAt
    -String signatureProof
    -DateTime revokedAt
    +isValid() boolean
    +revoke() void
  }
  class Transaction {
    <<complet>>
    -TransactionType type
    -decimal amount
    -String currency
    -TransactionStatus status
    -String providerRef
    -UUID firstApproverId
    -UUID secondApproverId
    +confirm(webhook) void
    +approve(approver) void
  }
  class PaymentMethod {
    <<complet>>
    -String type
    -String holder
    -String last4
    -String providerToken
    -boolean verified
    +verify(holder) boolean
  }
  class RiskLimit {
    <<complet>>
    -decimal maxExposure
    -JSON symbolLimits
    -boolean blocked
    +check(order) boolean
  }
  class Commission {
    <<complet>>
    -String period
    -decimal highWaterMark
    -decimal rate
    -decimal amount
    -String status
    +compute() decimal
  }
  class RunStatus {
    <<enumeration>>
    CONFIGURED
    ACTIVE
    RESTARTING
    STOPPED_BY_SYSTEM
    STOPPED
  }
  class AccountType {
    <<enumeration>>
    DEMO
    LIVE
  }
  class AccountRole {
    <<enumeration>>
    STANDARD
    FOLLOWER
    PROVIDER
  }
  class AccountStatus {
    <<enumeration>>
    ACTIVE
    ARCHIVED
    SUSPENDED
  }
  class UserStatus {
    <<enumeration>>
    ACTIVE
    SUSPENDED
    DELETED
  }
  class CopyMode {
    <<enumeration>>
    PROPORTIONAL
    FIXED_LOT
  }
  class TransactionType {
    <<enumeration>>
    DEPOSIT
    WITHDRAWAL
  }
  class TransactionStatus {
    <<enumeration>>
    PENDING
    TO_APPROVE
    APPROVED
    CONFIRMED
    REJECTED
  }

  User "1" --> "0..*" TradingAccount : owns
  User "1" --> "0..*" Notification : receives
  TradingAccount "1" *-- "0..*" Deal
  TradingAccount "1" *-- "0..*" AccountSnapshot
  TradingAccount "1" *-- "0..*" AccountStats
  TradingAccount "1" -- "0..1" ProviderProfile
  TradingAccount "1" -- "0..*" CopySubscription : source
  TradingAccount "1" -- "0..*" CopySubscription : follower
  CopySubscription "1" *-- "0..*" CopyExecution
  TradingAccount "1" -- "0..*" BotInstance : drives
  Bot "1" -- "0..*" BotInstance : instantiated as
  BotInstance "1" *-- "0..*" BotLog
  BotInstance "0..*" --> "0..*" PriceBar : analyses
  Notification "0..*" --> "0..1" CopySubscription : about
  Notification "0..*" --> "0..1" BotInstance : about

  User "1" .. "0..*" KycVerification
  User "1" .. "0..*" SuitabilityAnswer
  User "1" .. "0..*" PaymentMethod
  TradingAccount "1" .. "0..*" Transaction
  Transaction "0..*" .. "1" PaymentMethod
  User "0..1" .. "0..*" Transaction : approves
  CopySubscription "1" .. "0..*" CopyMandate : history
  CopySubscription "1" .. "0..*" Commission
  Commission "0..1" .. "0..1" Transaction : paid by
  TradingAccount "1" .. "0..1" RiskLimit

  Mt5Gateway <|.. MetaApiGateway
  Mt5Gateway <|.. ManagerApiGateway
  Mt5Gateway <|.. FakeMt5Gateway
  TradingAccount ..> Mt5Gateway : uses
  User "1" --> "0..*" AuditLog : actor

  CopySubscription ..> RunStatus
  CopySubscription ..> CopyMode
  BotInstance ..> RunStatus
  TradingAccount ..> AccountType
  TradingAccount ..> AccountRole
  TradingAccount ..> AccountStatus
  User ..> UserStatus
  Transaction ..> TransactionType
  Transaction ..> TransactionStatus
```
