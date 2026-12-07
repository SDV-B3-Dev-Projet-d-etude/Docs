# Diagramme de séquence — Copy trading et bot de trading

Scénarios S3 et S4 du cahier des charges de développement. Produit complet : contrôle de risque avant envoi, commission (copie) calculée chaque mois.

```mermaid
sequenceDiagram
  autonumber
  actor Trader as Trader copieur
  actor Fournisseur
  participant Web as Application web
  participant API as Passerelle API
  participant Svc as Service Copy / Bots
  participant DB as PostgreSQL
  participant GW as Mt5Gateway
  participant MT5 as Serveur MT5

  Note over Trader,MT5: Activation de la copie ou du bot
  Trader->>Web: choisir un fournisseur ou un bot, régler montant, SL/TP, perte max
  Web->>API: POST /copy-subscriptions ou /bot-instances (jeton)
  API->>API: vérifier le jeton et le rôle
  API->>Svc: créer la copie ou le bot
  Svc->>DB: vérifier paramètres, solde, KYC, mandat
  DB-->>Svc: résultat de la vérification

  alt dossier non conforme
    Svc-->>API: refus (motif)
    API-->>Web: erreur 422
    Web-->>Trader: corriger le dossier
  else dossier conforme
    Svc->>DB: enregistrer (statut Active)
    Svc-->>API: copie ou bot actif
    API-->>Web: 201 Created
    Web-->>Trader: copie ou bot activé
  end

  Note over Trader,MT5: Exécution
  loop tant que la copie ou le bot est Active
    alt mode copie
      Fournisseur->>MT5: ouvrir, modifier ou fermer une position
      MT5->>GW: événement « position du fournisseur »
      GW->>Svc: ordre du fournisseur (Redis Streams)
    else mode bot
      MT5->>GW: nouveau prix
      GW->>Svc: prix
      Svc->>Svc: calculer le signal du bot
    end

    Svc->>Svc: calculer le volume, vérifier la perte max

    break perte max atteinte
      Svc->>DB: statut « Arrêtée par le système »
      Svc-->>Web: notification (WebSocket)
      Web-->>Trader: copie ou bot arrêté
    end

    Svc->>GW: envoyer l'ordre (clé d'idempotence)
    GW->>MT5: ordre
    alt ordre accepté
      MT5-->>GW: position ouverte ou fermée
    else ordre refusé
      MT5-->>GW: refus (marge insuffisante, marché fermé)
    end
    GW-->>Svc: résultat
    Svc->>DB: enregistrer le résultat et la piste d'audit
    Svc-->>Web: mise à jour (WebSocket)
    Web-->>Trader: position, P&L ou refus
  end
```
