# Diagramme de déploiement — V1 démo

Bleu : V1 démo · blanc en pointillés : produit complet uniquement.

Nœuds, artefacts, ports et protocoles repris de la section « Déploiement » du cahier des charges de développement ; zones, VLAN, adressage et flux repris du cahier des charges réseau et infrastructure. Toutes les VM tournent sur l'hyperviseur Hyper-V de l'école ; le pare-feu refuse tout par défaut et n'autorise que les flux dessinés.

```mermaid
flowchart TB
  subgraph INT["Internet"]
    direction LR
    CLIENT["«device» Poste client<br/>Navigateur web<br/>«artifact» Application web React"]
    ADMIN["«device» Poste administrateur<br/>client WireGuard"]
    PRIX["⚙️ Source de prix XAUUSD «système»"]
    MAIL["⚙️ Service e-mail SMTP «système»"]
    PRESTA["⚙️ «complet» Prestataires KYC et paiement"]
  end

  WAF["«complet» Anti-DDoS + WAF"]
  FW["«device» Pare-feu OPNsense<br/>refus par défaut · VPN WireGuard 10.10.200.0/24"]

  subgraph DMZ["Zone DMZ — VLAN 10 · 10.10.10.0/24"]
    RP["«device» VM Linux — Reverse proxy<br/>«executionEnvironment» Nginx + certificat Let's Encrypt<br/>«artifact» fichiers statiques de l'application web<br/>:80 redirige · :443 HTTPS et WSS"]
  end

  subgraph APP["Zone Applications — VLAN 20 · 10.10.20.0/24"]
    subgraph HAPP["«device» VM Linux — Hôte applicatif · Docker + Docker Compose"]
      GW["«container» trading-gateway (NestJS) :3000"]
      SVC["«container» svc-trading · svc-analyse · svc-copy · svc-bots · svc-notifications<br/>NestJS · :3001 à :3005 · 2 instances par service sans état"]
      KC["«container» Keycloak (OIDC + TOTP) :8080"]
    end
    subgraph HMT5["«device» VM Windows Server — Serveur MT5"]
      BR["«artifact» mt5-gateway (.NET 8, API Manager) :5000"]
      MT5["«executionEnvironment» MetaTrader 5 Server démo<br/>groupes démo · XAUUSD · leviers 30:1 et 20:1"]
    end
  end

  subgraph DATA["Zone Données — VLAN 30 · 10.10.30.0/24"]
    subgraph HDB["«device» VM Linux — Hôte données · Docker"]
      PG["«container» PostgreSQL 16 + TimescaleDB :5432"]
      RD["«container» Redis 7 :6379<br/>cache · pub/sub · Redis Streams"]
    end
  end

  subgraph ADM["Zone Administration — VLAN 99 · 10.10.99.0/24"]
    subgraph HSUP["«device» VM Linux — Hôte supervision · Docker · accès VPN uniquement"]
      PROM["«container» Prometheus :9090"]
      GRAF["«container» Grafana :3000"]
      LOKI["«container» Loki :3100"]
      SAV["«artifact» Outil de sauvegarde<br/>nuit + points de contrôle Hyper-V"]
    end
  end

  TRR["«complet» Zone Trading réel — VLAN 40<br/>Serveur MT5 réel isolé"]
  OFF["«complet» Sauvegarde hors site<br/>copies chiffrées immuables"]

  CLIENT -- "HTTPS 443 · WSS" --> FW
  PRESTA -. "webhooks 443, liste blanche d'IP" .-> WAF
  WAF -.-> FW
  ADMIN -- "WireGuard" --> FW
  FW -- "80, 443" --> RP
  FW -- "VPN : 22, 443" --> HSUP

  RP -- "HTTP interne :3000 · API et WebSocket" --> GW
  RP -- "OIDC :8080" --> KC
  GW -- "HTTP interne" --> SVC
  GW -- "vérification des jetons" --> KC
  SVC -- "HTTP :5000" --> BR
  BR -- "API Manager" --> MT5
  BR -- "Redis Streams · deal.opened" --> RD
  SVC -- "PostgreSQL 5432" --> PG
  SVC -- "Redis 6379" --> RD
  KC -- "PostgreSQL 5432" --> PG

  MT5 -- "443 sortant" --> PRIX
  SVC -- "SMTP 587 sortant" --> MAIL

  PROM -. "/metrics, exporters" .-> HAPP
  PROM -. "exporters" .-> HDB
  LOKI -. "logs JSON via Promtail" .-> HAPP
  SAV -. "sauvegarde chaque nuit" .-> PG
  SAV -. "copie chiffrée" .-> OFF
  BR -. "ordres réels" .-> TRR

  classDef v1 fill:#7FD0F5,stroke:#000,color:#000
  classDef ext fill:#FFFFFF,stroke:#000,color:#000
  classDef complet fill:#FFFFFF,stroke:#000,stroke-dasharray: 5 5,color:#000
  class RP,GW,SVC,KC,BR,MT5,PG,RD,PROM,GRAF,LOKI,SAV,FW v1
  class CLIENT,ADMIN,PRIX,MAIL ext
  class WAF,PRESTA,TRR,OFF complet
```

## Lecture

- Seul le reverse proxy reçoit du trafic d'Internet (ports 80 et 443) ; l'administration passe uniquement par le VPN WireGuard.
- Seul mt5-gateway parle au serveur MT5 ; les services l'appellent en HTTP interne et il publie les événements MT5 dans Redis Streams.
- Les services sans état tournent en 2 instances pour tenir la cible « reprise en moins d'une minute ».
- Prometheus collecte le `/metrics` de chaque service et les exporters des VM ; Promtail envoie les logs JSON à Loki, conservés 30 jours.

## Points à valider entre les équipes

- **Ports DMZ → Applications** : le cahier réseau autorise 443 et 8080, le cahier de développement place la passerelle sur 3000 et Keycloak sur 8080. Il faut ouvrir 3000 ou publier la passerelle sur 443.
- **Arrêt d'un serveur applicatif** : avec un seul hôte applicatif, les 2 instances tombent ensemble si la VM s'arrête. Un deuxième hôte applicatif est nécessaire pour réussir le test de panne des critères d'acceptation.
