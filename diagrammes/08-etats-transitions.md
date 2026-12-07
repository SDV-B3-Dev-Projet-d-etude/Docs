# Diagramme d'états-transitions — Copie ou bot de trading (produit complet)

- Pointillés : produit complet, comptes réels uniquement (CPY-07, BOT-06). En V1 démo : Configurée → Active.
- CPY-05 / BOT-04 : arrêt à tout moment, avec ou sans clôture des positions. DEV-BOT-01 : 3 plantages en 10 min.
- Déclencheur : ordre du fournisseur [copie] ou signal du bot [bot].

```mermaid
stateDiagram-v2
  state "Configurée" as Configuree
  state "Validation réglementaire" as Validation
  state "Active" as Active
  state "En redémarrage" as Redemarrage
  state "Arrêtée par le système" as ArretSysteme
  state "Arrêtée" as Arretee

  Configuree : entry / valider les paramètres
  Validation : do / mandat ou avertissement
  Active : do / attendre un déclencheur
  Redemarrage : entry / relancer, compteur +1
  ArretSysteme : entry / notifier le trader
  Arretee : entry / clôturer ou garder les positions

  [*] --> Configuree
  Configuree --> Validation : activer [compte réel]
  Validation --> Configuree : [refusé]
  Validation --> Active : [accepté]
  Configuree --> Active : activer [compte démo]

  Active --> Active : déclencheur / envoyer un ordre
  Active --> Redemarrage : plantage [bot]
  Redemarrage --> Active : [relancé]
  Redemarrage --> ArretSysteme : [bot - 3 plantages en 10 min]
  Active --> ArretSysteme : [perte max ou suspension ou fournisseur retiré]
  ArretSysteme --> Configuree : relancer
  Active --> Arretee : arrêter
  Arretee --> [*]

  classDef v1 fill:#7FD0F5,stroke:#000,color:#000
  classDef complet fill:#FFFFFF,stroke:#000,stroke-dasharray:5 5,color:#000
  class Configuree,Active,Redemarrage,ArretSysteme,Arretee v1
  class Validation complet
```
