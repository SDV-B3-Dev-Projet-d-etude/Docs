# Diagramme de séquence S1 — Inscription et première connexion avec TOTP

Scénario S1 du cahier des charges de développement : AUTH-01, AUTH-02, AUTH-04, AUTH-05, DEV-AUTH-01, CPT-01, DEV-CPT-01.

- Les messages envoyés aux objets (`utilisateur : User`, `compte : TradingAccount`, `Mt5Gateway`) sont les méthodes du [diagramme de classes](10-classes.md).
- Aucun mot de passe ne passe par nos services : l'inscription, la connexion et le TOTP se font sur les pages Keycloak (DEV-AUTH-01).
- Le scénario va jusqu'à la création du premier compte démo, comme le premier critère d'acceptation de la V1.

```mermaid
sequenceDiagram
  autonumber
  actor V as Visiteur
  participant Web as Application web
  participant KC as Keycloak
  participant Mail as Service e-mail
  participant API as Passerelle API
  participant Svc as Service Trading
  participant U as utilisateur : User
  participant C as compte : TradingAccount
  participant GW as «interface» Mt5Gateway

  Note over V,Mail: Inscription (AUTH-01)
  V->>Web: cliquer sur « Créer un compte »
  Web->>KC: rediriger vers la page d'inscription
  V->>KC: saisir l'e-mail et le mot de passe
  KC->>KC: vérifier la politique de mot de passe
  KC->>Mail: envoyer le lien de confirmation
  Mail-->>V: e-mail de confirmation
  opt e-mail non reçu ou lien expiré (AUTH-05)
    V->>KC: demander un nouvel e-mail
    KC->>Mail: envoyer un nouveau lien
  end
  V->>KC: cliquer sur le lien de confirmation
  KC-->>V: adresse confirmée

  Note over V,GW: Première connexion avec TOTP (AUTH-02, DEV-AUTH-01)
  V->>Web: se connecter
  Web->>Web: générer code_verifier et code_challenge (PKCE)
  Web->>KC: demande d'autorisation (client_id, code_challenge)
  V->>KC: e-mail et mot de passe
  KC-->>V: QR code d'enrôlement TOTP
  V->>KC: premier code TOTP
  break 5 échecs consécutifs (AUTH-04)
    KC-->>V: compte bloqué 15 minutes
  end
  KC-->>Web: code d'autorisation
  Web->>KC: échanger le code (code_verifier)
  KC-->>Web: jeton d'accès (JWT) et jeton de rafraîchissement

  Web->>API: GET /api/v1/me (Bearer)
  API->>API: vérifier signature, expiration, audience et rôle trader
  API->>Svc: lire le profil (jeton)
  Svc->>U: creerDepuisJeton(jeton)
  U-->>Svc: utilisateur (créé à la première connexion)
  Svc-->>API: profil
  API-->>Web: 200 OK
  Web-->>V: page « Mes comptes » (vide)

  Note over V,GW: Premier compte démo (CPT-01, DEV-CPT-01)
  V->>Web: cliquer sur « Créer un compte démo »
  Web->>API: POST /api/v1/accounts (Bearer)
  API->>Svc: créer un compte démo
  Svc->>U: ouvrirCompte(DEMO)
  break l'utilisateur a déjà 5 comptes
    U-->>Svc: refus
    Svc-->>API: 409 Conflict (RFC 9457)
    API-->>Web: 409 Conflict
  end
  U->>C: «create» (type DEMO, solde initial 10 000 €)
  C->>GW: creerCompte(groupe démo, 10 000 €)
  GW-->>C: login, mot de passe trader et investisseur
  C-->>U: compte (seul le login est enregistré)
  U-->>Svc: compte : TradingAccount
  Svc-->>API: 201 Created + identifiants MT5
  API-->>Web: 201 Created
  Web-->>V: identifiants MT5 affichés une seule fois
```
