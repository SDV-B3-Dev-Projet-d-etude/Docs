# Diagramme de déploiement — V1 (environnement de démo) et produit complet

Repris de la section « Déploiement » du cahier des charges de développement. L'équipe serveur installe les nœuds, l'équipe dev livre les artefacts.

- Notation UML dans les libellés : `«device»` (matériel), `«node»` (nœud), `«executionEnvironment»` (environnement d'exécution), `«artifact»` (élément déployé). Chaque lien porte son protocole et son port.
- Bleu : V1 démo et produit complet · blanc en pointillés : produit complet uniquement.
- Les services sont sans état et tournent en 2 instances minimum (exigence de disponibilité). Seuls 80 et 443 sont exposés sur Internet ; la supervision n'est joignable que par le VPN d'administration.
- Ports des services : 3001 à 3005 dans l'ordre svc-trading, svc-analyse, svc-copy, svc-bots, svc-notifications (proposition, à confirmer avec l'équipe serveur).

```mermaid
flowchart LR
  subgraph CLIENT["«device» Poste client"]
    NAV["«executionEnvironment» Navigateur web<br/>«artifact» Application web React"]
  end

  subgraph DMZ["Zone DMZ"]
    RP["«node» VM Linux · Nginx + TLS<br/>«artifact» configuration Nginx<br/>«artifact» fichiers statiques du front<br/>ports 80, 443"]
  end

  subgraph ZAPP["Zone Applications"]
    subgraph HAPP["«node» Hôte applicatif · VM Linux"]
      subgraph DOCKER["«executionEnvironment» Docker + Docker Compose"]
        GWY["«artifact» trading-gateway :3000"]
        STR["«artifact» svc-trading :3001"]
        SAN["«artifact» svc-analyse :3002"]
        SCO["«artifact» svc-copy :3003"]
        SBO["«artifact» svc-bots :3004"]
        SNO["«artifact» svc-notifications :3005"]
        KC["«artifact» Keycloak :8080<br/>realm exporté en JSON"]
      end
    end
    subgraph HMT5["«node» Serveur MT5 · VM Windows Server"]
      MT5["«artifact» Serveur MetaTrader 5 démo"]
      BRIDGE["«artifact» mt5-gateway :5000<br/>.NET 8, API Manager"]
    end
  end

  subgraph ZDATA["Zone Données"]
    subgraph HDATA["«node» Hôte données · VM Linux, Docker"]
      PG[("«artifact» PostgreSQL 16 + TimescaleDB :5432")]
      RD[("«artifact» Redis 7 :6379")]
    end
  end

  subgraph ZADM["Zone Administration · VPN uniquement"]
    SUP["«node» Hôte supervision · VM Linux, Docker<br/>Prometheus :9090 · Grafana :3000 · Loki :3100<br/>outil de sauvegarde"]
  end

  subgraph EXT["Systèmes externes"]
    PRIX["Source de prix XAUUSD"]
    SMTP["Service d'envoi d'e-mails"]
    META["MetaApi (développement uniquement)"]
    PSP["Prestataires KYC et paiement"]
  end

  NAV -->|HTTPS 443, WSS| RP
  NAV -->|OIDC, HTTPS 443| RP
  RP -->|HTTP 3000 /api et /ws| GWY
  RP -->|HTTP 8080 /auth| KC
  GWY -->|HTTP 3001 à 3005| STR
  GWY --> SAN
  GWY --> SCO
  GWY --> SBO
  GWY --> SNO
  GWY -.->|clés JWKS| KC
  STR -->|HTTP 5000| BRIDGE
  SCO -->|HTTP 5000| BRIDGE
  SBO -->|HTTP 5000| BRIDGE
  BRIDGE -->|API Manager MT5| MT5
  DOCKER -->|PostgreSQL 5432| PG
  DOCKER -->|Redis 6379, Redis Streams| RD
  MT5 -->|sortie 443| PRIX
  SNO -->|SMTP sortie 587| SMTP
  KC -->|SMTP sortie 587| SMTP
  STR -.->|sortie 443, dev| META
  SUP -.->|collecte /metrics, logs JSON| DOCKER
  SUP -.->|sauvegardes| HDATA
  RP -.->|webhooks entrants 443| PSP

  classDef v1 fill:#7FD0F5,stroke:#000,color:#000
  classDef complet fill:#FFFFFF,stroke:#000,stroke-dasharray:5 5,color:#000
  classDef ext fill:#FFFFFF,stroke:#000,color:#000
  class NAV,RP,GWY,STR,SAN,SCO,SBO,SNO,KC,MT5,BRIDGE,PG,RD,SUP v1
  class PSP complet
  class PRIX,SMTP,META ext
```

## Produit complet

En production, l'hébergeur est situé dans l'UE, sur deux zones de disponibilité, avec un orchestrateur de conteneurs. Les serveurs MT5 démo et réel sont séparés. S'y ajoutent le service Conformité et paiements, les prestataires KYC et de paiement (API sortante en 443, webhooks entrants en 443 depuis leurs adresses IP), un anti-DDoS avec WAF et des bases répliquées.
