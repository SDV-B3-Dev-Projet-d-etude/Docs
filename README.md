# Plateforme de trading — Documentation de conception

Projet d'étude B3 Développeur — Sup de Vinci Nantes (2026-2027).

Plateforme de trading construite autour de MetaTrader 5, avec copy trading, analyse de compte et bots de trading. Le but à terme est de créer un broker en argent réel ; la **V1** est la première livraison, en **comptes démo uniquement**. Les documents et les diagrammes couvrent le **produit complet** : ce qui ne concerne que le produit complet est signalé (blanc en pointillés, mention «complet» ou note).

## Cahiers des charges

| Document | Contenu |
| --- | --- |
| [Cahier des charges — Développement](cahiers-des-charges/Cahier_des_charges_Developpement.pdf) | Exigences fonctionnelles, architecture applicative, données, API, déploiement, scénarios de séquence, livrables de conception |
| [Cahier des charges — Réseau et infrastructure](cahiers-des-charges/Cahier_des_charges_Reseau_Infrastructure.pdf) | Zones réseau, adressage, flux, serveurs, sécurité, supervision |
| [Cahier des charges commun](cahiers-des-charges/Cahier_des_charges_commun.pdf) | Vision, acteurs, exigences résumées, organisation des deux équipes, planning |

## Diagrammes UML (Mermaid)

Les diagrammes s'affichent directement sur GitHub. Chaque élément renvoie aux exigences du cahier des charges de développement (AUTH-01, TRD-03, CPY-05…).

| # | Diagramme | Fichier |
| --- | --- | --- |
| 1 | Cas d'utilisation général | [01-cas-utilisation-general.md](diagrammes/01-cas-utilisation-general.md) |
| 2 | Cas détaillé — S'inscrire et se connecter (TOTP) | [02-cas-detaille-inscription.md](diagrammes/02-cas-detaille-inscription.md) |
| 3 | Cas détaillé — Analyser l'état de ses comptes | [03-cas-detaille-analyse-comptes.md](diagrammes/03-cas-detaille-analyse-comptes.md) |
| 4 | Cas détaillé — Passer et gérer des ordres | [04-cas-detaille-ordres.md](diagrammes/04-cas-detaille-ordres.md) |
| 5 | Cas détaillé — Publier son profil de fournisseur | [05-cas-detaille-profil-fournisseur.md](diagrammes/05-cas-detaille-profil-fournisseur.md) |
| 6 | Cas détaillé — Suspendre un compte, une copie ou un bot | [06-cas-detaille-suspension.md](diagrammes/06-cas-detaille-suspension.md) |
| 7 | Activités — Copy trading et bot de trading | [07-activites.md](diagrammes/07-activites.md) |
| 8 | États-transitions — Copie ou bot | [08-etats-transitions.md](diagrammes/08-etats-transitions.md) |
| 9 | Séquence — Copy trading et bot de trading | [09-sequence.md](diagrammes/09-sequence.md) |
| 10 | Classes | [10-classes.md](diagrammes/10-classes.md) |
| 11 | MLD (modèle logique de données) | [11-mld.md](diagrammes/11-mld.md) |

## À venir

- Diagrammes de séquence des autres scénarios (S1, S2, S5, S6 du cahier de développement)
- Diagramme de déploiement
- DTAC (dossier technique d'architecture)

## Validation

Chaque nouveau diagramme ou modification passe par une **pull request** : l'enseignant la relit, commente si besoin, puis l'approuve.
