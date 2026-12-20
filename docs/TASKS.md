# Tâches

Statuts : `à faire`, `en cours`, `en revue`, `fait`, `bloqué`.
Avant de prendre une tâche, vérifie qu'elle n'est pas déjà attribuée et mets ton nom dans la colonne Responsable.

| ID | Tâche | Responsable | Statut | Branche | Dépend de | Prochaine étape |
|---|---|---|---|---|---|---|
| T0.1 | Déposer l'image du plan de carte dans `docs/map/` | Colin | à faire | `colin/map-plan` | — | Commit de l'image + légende |
| T0.2 | Créer la place Team Create et y inviter Colin | Hugo | en cours | — | — | Place créée ; inviter Colin |
| T0.3 | Relire et valider INTERFACES.md v1 | Hugo, Colin | à faire | — | T0.1 | Commentaires sur la PR |
| T0.4 | Proposer la liste des monuments, distances et stations | Claude (Hugo) | à faire | `gameplay/map-proposal` | T0.1 | Analyse du plan |
| T1.1 | Structure des scripts dans `scripts/` et guide d'import dans Studio | Claude (Hugo) | fait | `gameplay/scripts-setup` | T0.2 | — |
| T1.2 | Scène de test gameplay avec marqueurs placeholder | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.1 | — |
| T1.3 | Système d'interaction (E, mobile, manette), une seule interaction prioritaire | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.1 | — |
| T1.4 | Inventaire (sacoche) et argent, côté serveur | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.1 | — |
| T1.5 | Mini-jeu de vol à la tire + premier vol garanti | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.3, T1.4 | — |
| T1.6 | Receleur et vente | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.4 | — |
| T1.7 | Boutique et kit de crochetage | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.4 | — |
| T1.8 | Mini-jeu de crochetage et porte synchronisée | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.3, T1.7 | — |
| T1.9 | Blockout La Chapelle (rues, maison, ruelle, boutique) | Colin | à faire | `colin/map-la-chapelle` | T0.1, T0.3 | — |
| T2.1 | Tutoriel guidé en 7 étapes, objectif et flèche | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.5 à T1.8 | Adapter au quartier réel |
| T2.2 | Sauvegarde DataStore avec verrou de session | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.4 | Tester avec 2 joueurs |
| T2.3 | Habitants des maisons (perception, fuite, signalement) et niveau de recherche | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.8 | — |
| T2.4 | Gameplay branché sur la carte Barbès / La Chapelle | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.9 | Corriger `kitchen` dans `bld_lch_house_01` (Colin) |
| T2.5 | Portiques de métro (`metro_gate`) | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.9 | Équilibrer le prix (10 €) |
| T2.6 | Police, arrestation et prison provisoire | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.3 | Prison de la Santé (Colin) |
| T2.7 | Banque et ATM | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.6 | Poser les ATM (Colin) |
| T2.8 | Fraude et contrôles de police dans le métro | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.5, T2.6 | — |
| T2.9 | Mini-carte, grande carte et trajet GPS | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.9 | — |
| T2.10 | Expérience, niveaux et message de quartier | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.4 | Équilibrer les gains et les paliers |
| T2.11 | Profils de passants variés | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.7 | Équilibrer butin et risque |
| T2.12 | Réglages : aide aux mini-jeux et touches modifiables | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.2 | Tester à la manette et sur téléphone |
| T2.13 | Personnages éloignés simplifiés et panneau de débogage | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.7, T2.6 | Mesurer avec plus de passants |
| T2.14 | Contrôles de police aux portiques (accepter ou courir) | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.8 | Équilibrer la fréquence et l’amende |
| T2.15 | Passants : pauses, vêtements variés, témoins d’un vol raté | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.11 | — |
| T2.16 | Jeter un objet de la sacoche, personnages protégés des chutes | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.14 | — |
| T2.17 | Interface adaptée aux petits écrans, jeu en paysage | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.12 | Essayer sur un vrai téléphone |
| T2.18 | Jeter un objet à la manette | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.16 | Essayer avec une vraie manette |
| T2.19 | Tutoriel fiable après arrestation, mort ou reconnexion | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.1, T2.6 | Essayer à 2 joueurs |
| T2.20 | Braquage fictif de supérette | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.1 | Essayer à 2 joueurs, manette et tactile |
| T2.21 | Simulation de l’économie, un tir = un cran de recherche | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.20 | Mesurer les temps réels en jeu |
| T2.22 | Fenêtres à casser | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T1.8 | Poser des vitres sur la carte (Colin) |
| T2.23 | Kit de précision, grande sacoche, maisons plus rentables | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.21 | Déplacer `loot_lch_house_01_b` (Colin) |
| T2.24 | Écran « Commandes et conseils », fin du tutoriel | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.1 | Objectif facultatif quand un 2e quartier existera |
| T2.25 | Police : recherche autour du dernier endroit connu | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.6 | Essayer avec le métro et à 2 joueurs |
| T2.26 | Métro : 6 lignes, correspondances, stations à venir | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.23 | Marqueurs des 20 autres stations (Colin) |
| T2.27 | Limites de fréquence et contrôle des demandes | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.26 | Décider pour Server Authority |
| T2.28 | Versions et contrôle des sauvegardes | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.26 | Essayer un départ pendant le chargement |
| T2.29 | Prison de la Santé branchée | Claude (Hugo) | en revue | `gameplay/scripts-setup` | T2.6 | Poser le sol devant la prison (Colin) |
