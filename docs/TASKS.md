# Tâches

Statuts : `à faire`, `en cours`, `en revue`, `fait`, `bloqué`.
Avant de prendre une tâche, vérifie qu'elle n'est pas déjà attribuée et mets ton nom dans la colonne Responsable.

| ID | Tâche | Responsable | Statut | Branche | Dépend de | Prochaine étape |
|---|---|---|---|---|---|---|
| T0.1 | Déposer l'image du plan de carte dans `docs/map/` | Colin | à faire | `colin/map-plan` | — | Commit de l'image + légende |
| T0.2 | Créer la place Team Create et y inviter Colin | Hugo | à faire | — | — | Partager l'accès de la place |
| T0.3 | Relire et valider INTERFACES.md v1 | Hugo, Colin | à faire | — | T0.1 | Commentaires sur la PR |
| T0.4 | Proposer la liste des monuments, distances et stations | Claude (Hugo) | à faire | `gameplay/map-proposal` | T0.1 | Analyse du plan |
| T1.1 | Structure des scripts dans `scripts/` et guide d'import dans Studio | Claude (Hugo) | à faire | `gameplay/scripts-setup` | T0.2 | — |
| T1.2 | Scène de test gameplay avec marqueurs placeholder | Claude (Hugo) | à faire | `gameplay/test-scene` | T1.1 | — |
| T1.3 | Système d'interaction (E, mobile, manette), une seule interaction prioritaire | Claude (Hugo) | à faire | `gameplay/interaction` | T1.1 | — |
| T1.4 | Inventaire (sacoche) et argent, côté serveur | Claude (Hugo) | à faire | `gameplay/inventory` | T1.1 | — |
| T1.5 | Mini-jeu de vol à la tire + premier vol garanti | Claude (Hugo) | à faire | `gameplay/pickpocket` | T1.3, T1.4 | — |
| T1.6 | Receleur et vente | Claude (Hugo) | à faire | `gameplay/fence` | T1.4 | — |
| T1.7 | Boutique et kit de crochetage | Claude (Hugo) | à faire | `gameplay/shop` | T1.4 | — |
| T1.8 | Mini-jeu de crochetage et porte synchronisée | Claude (Hugo) | à faire | `gameplay/lockpick` | T1.3, T1.7 | — |
| T1.9 | Blockout La Chapelle (rues, maison, ruelle, boutique) | Colin | à faire | `colin/map-la-chapelle` | T0.1, T0.3 | — |
