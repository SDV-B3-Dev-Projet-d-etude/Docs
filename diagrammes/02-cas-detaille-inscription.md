# Cas d'utilisation détaillé — S'inscrire et se connecter (TOTP)

Tous les cas de la plateforme sauf l'inscription exigent une connexion avec TOTP. Rôles Keycloak : trader, provider, admin, vérifiés par la passerelle sur chaque route (DEV-AUTH-02).

```mermaid
flowchart LR
  V["👤 Visiteur"]
  U["👤 Utilisateur inscrit"]
  T["👤 Trader"]
  F["👤 Fournisseur"]
  A["👤 Administrateur"]
  KC["⚙️ Keycloak «système»"]
  MAIL["⚙️ Service e-mail «système»"]

  T -- hérite de --> U
  A -- hérite de --> U
  F -- hérite de --> T

  subgraph P["Plateforme de trading — Authentification"]
    INSC(["S'inscrire (AUTH-01)"])
    SAISIE(["Saisir e-mail et mot de passe (AUTH-01)"])
    CONF(["Confirmer l'adresse e-mail (AUTH-01)"])
    RENV(["Renvoyer l'e-mail de confirmation (AUTH-05)"])
    CONN(["Se connecter OIDC + PKCE (DEV-AUTH-01)"])
    AUTH(["S'authentifier par e-mail et mot de passe (DEV-AUTH-01)"])
    TOTP(["Saisir le code TOTP (AUTH-02)"])
    ENROL(["Enrôler le TOTP, scanner le QR code (AUTH-02)"])
    BLOQ(["Bloquer le compte 15 min (AUTH-04)"])
    APP(["Notifier un nouvel appareil par e-mail (AUTH-04, NOT-01)"])
    MDP(["Réinitialiser le mot de passe (AUTH-05)"])
    DECO(["Se déconnecter (AUTH-05)"])
  end

  V --- INSC
  U --- CONN
  U --- DECO

  INSC -.->|«include»| SAISIE
  INSC -.->|«include»| CONF
  RENV -.->|«extend» e-mail non reçu ou lien expiré| CONF

  CONN -.->|«include»| AUTH
  CONN -.->|«include»| TOTP
  ENROL -.->|«extend» première connexion| CONN
  BLOQ -.->|«extend» 5 échecs consécutifs| CONN
  APP -.->|«extend» appareil inconnu| CONN
  MDP -.->|«extend» mot de passe oublié| CONN

  SAISIE --- KC
  AUTH --- KC
  TOTP --- KC
  DECO --- KC
  CONF --- MAIL
  RENV --- MAIL
  APP --- MAIL
  MDP --- MAIL

  classDef uc fill:#7FD0F5,stroke:#000,color:#000
  classDef actor fill:#FFFFFF,stroke:#FFFFFF,color:#000
  class INSC,SAISIE,CONF,RENV,CONN,AUTH,TOTP,ENROL,BLOQ,APP,MDP,DECO uc
  class V,U,T,F,A,KC,MAIL actor
```
