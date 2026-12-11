# Diagramme de séquence — Copy trading et bot de trading

Scénarios S3 et S4 du cahier des charges de développement. Produit complet : contrôle de risque avant envoi, commission (copie) calculée chaque mois.

Ce **diagramme de séquence** détaille l'activation via les routes **`POST /copy-subscriptions`** et **`POST /bot-instances`** (contrôles d'accès `401/403` et de conformité `422`/`201`), la boucle d'exécution **copie** (flux d'événements) et **bot** (signaux de marché) avec vérification **pré-ordre** (`RiskLimit.verifier`) et arrêt automatique **`ARRETEE_SYSTEME`**, l'envoi idempotent vers **MT5** avec mise à jour **WebSocket** et base, puis le calcul mensuel des **commissions**.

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
  Web->>API: POST /copy-subscriptions ou POST /bot-instances (jeton)
  API->>API: vérifier le jeton (keycloakId) et le rôle (RoleCompte)
  alt jeton invalide ou rôle non autorisé
    API-->>Web: erreur 401 / 403
    Web-->>Trader: accès refusé
  else jeton et rôle valides
    API->>Svc: créer la copie ou le bot (CONFIGUREE)
    Svc->>DB: vérifier paramètres, solde, KYC, suitability, mandat
    DB-->>Svc: résultat de la vérification

    alt dossier non conforme
      Svc-->>API: refus (motif)
      API-->>Web: erreur 422
      Web-->>Trader: corriger le dossier
    else dossier conforme
      Svc->>DB: enregistrer (statut ACTIVE, piloteParBot=true si bot)
      Svc-->>API: copie ou bot actif (ACTIVE)
      API-->>Web: 201 Created
      Web-->>Trader: copie ou bot activé
    end
  end

  Note over Trader,MT5: Exécution
  loop tant que la copie ou le bot est ACTIVE
    alt mode copie
      Fournisseur->>MT5: ouvrir, modifier ou fermer une position
      MT5->>GW: événement « position du fournisseur »
      GW->>Svc: ordre du fournisseur (Redis Streams)
    else mode bot
      MT5->>GW: nouveau prix (PriceBar)
      GW->>Svc: prix (PriceBar)
      Svc->>Svc: calculer le signal du bot (calculerSignal)
    end

    Svc->>Svc: calculer le volume (SL/TP), vérifier perte max et RiskLimit.verifier(ordre)

    break perte max atteinte ou RiskLimit.bloque
      Svc->>DB: statut ARRETEE_SYSTEME, arreter(cloturer)
      opt cloturer == true sur copie
        Svc->>GW: clôturer positions ouvertes sur MT5
        GW->>MT5: clôture positions
      end
      Svc->>DB: enregistrer Notification (envoyer)
      Svc-->>Web: notification (WebSocket)
      Web-->>Trader: copie ou bot arrêté (ARRETEE_SYSTEME)
    end

    Svc->>GW: envoyer l'ordre (clé d'idempotence)
    GW->>MT5: ordre
    alt incident connexion / redémarrage
      Svc->>DB: statut EN_REDEMARRAGE (redemarrages++)
      GW-->>Svc: reconnexion / reprise
      Svc->>DB: statut ACTIVE
    else ordre accepté
      MT5-->>GW: position ouverte ou fermée
    else ordre refusé
      MT5-->>GW: refus (marge insuffisante, marché fermé)
    end
    GW-->>Svc: résultat
    Svc->>DB: enregistrer Deal / CopyExecution / BotLog, AccountSnapshot et Notification
    Svc-->>Web: mise à jour (WebSocket)
    Web-->>Trader: position, P&L ou refus
  end

  Note over Trader,MT5: Clôture mensuelle des commissions (produit complet)
  opt clôture mensuelle (copie)
    Svc->>DB: lire AccountStats et dernière Commission (highWaterMark)
    Svc->>Svc: calculer commission (Commission.calculer())
    Svc->>DB: enregistrer Commission et Transaction associée
  end
```
