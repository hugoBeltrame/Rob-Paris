# Décisions

Ce fichier liste les décisions validées par Hugo et Colin, les hypothèses encore ouvertes et leurs raisons.
Une décision n'entre dans « Validées » qu'après accord explicite d'un des deux développeurs.

## Validées

| # | Date | Décision | Validée par | Raison / remarque |
|---|---|---|---|---|
| D1 | 2026-12-18 | Moteur : **Roblox Studio**, langage **Luau** | Hugo | Choix des créateurs |
| D2 | 2026-12-18 | Mode de jeu : **multijoueur** | Hugo | Toute la logique sensible (argent, butin, inventaire, recherche, arrestation) est **autoritaire côté serveur** |
| D3 | 2026-12-18 | Vue **troisième personne** | Hugo | |
| D4 | 2026-12-18 | Plateformes : **toutes celles de Roblox sauf la VR** (PC, mobile, console, tablette) | Hugo | Les contrôles et l'interface doivent prévoir le tactile et la manette, pas seulement le clavier/souris |
| D5 | 2026-12-18 | Hugo = gameplay (instance Claude de Hugo), Colin = carte | Hugo | Voir CLAUDE.md §2.1 |
| D6 | 2026-12-18 | Le plan de carte sera une **image déposée par Colin** sur GitHub | Hugo | Emplacement proposé : `docs/map/` |
| D7 | 2026-12-18 | Outillage : **Roblox Studio seul + Team Create**, sans Rojo | Hugo | Le jeu vit dans la place Team Create. GitHub contient la documentation et une **copie texte des scripts** (`scripts/`, voir README de ce dossier) pour l'historique et la relecture |
| D8 | 2026-12-18 | Le joueur apparaît devant la station **Barbès-Rochechouart** ; le tutoriel se déroule **boulevard de la Chapelle** | Hugo | Proposition du plan de Colin (MAP_PLAN.md, C6) ; remplace « apparition à La Chapelle » du CLAUDE.md §3.1 et §5 |
| D9 | 2026-12-18 | Arrestation : 30 % du liquide perdu, butin saisi, matériel conservé, 30 s de détention (valeurs de départ) | Hugo | « Fais tout ce que tu veux » : valeurs à rééquilibrer après tests |
| D10 | 2026-12-18 | Métro **payant**. Le joueur peut **frauder** ; si un policier est présent, la fraude déclenche une poursuite | Hugo | |
| D11 | 2026-12-18 | Bouton « Nouvelle partie » visible **uniquement dans Studio** pour rejouer le tutoriel | Hugo | Efface la sauvegarde de test |

## En attente de validation

| # | Sujet | Proposition | Bloque |
|---|---|---|---|
| H2 | Touche d'interaction multi-plateforme | `E` au clavier, bouton contextuel à l'écran sur mobile, `X`/bouton face sur manette, via `ProximityPrompt` ou un système maison | Interaction, mini-jeux |
| H3 | Mini-jeux sur mobile | Une touche à l'écran remplace E pendant les mini-jeux | Vol, crochetage |
| H4 | Taille d'un serveur | Valeur de départ proposée : 12 à 20 joueurs | Densité PNJ, police, butin partagé |
| H5 | Butin des maisons en multijoueur | Butin **par joueur** (instancié) ou **partagé** avec réapparition | Cambriolage |
| H6 | Persistance | `DataStoreService` : tutoriel, niveau, XP, inventaire, équipement, liquide, banque, version de sauvegarde | Sauvegarde |
| H7 | Style graphique | À définir (réaliste, semi-réaliste, stylisé) | Carte, personnages |
| H8 | Échelle de Paris et quartiers prioritaires | À valider sur le plan de Colin | Carte, GPS, métro |

## Conséquences directes du multijoueur sur Roblox

- Le client n'envoie que des **intentions** (« je veux interagir avec X », « j'ai appuyé à tel moment »). Le serveur vérifie la distance, l'état, l'équipement et la capacité, puis décide du résultat.
- Les mini-jeux de timing tournent côté client pour la fluidité, mais le serveur valide le résultat (horodatage plausible, cible toujours valide, une seule récompense).
- Deux joueurs ne peuvent pas voler le même PNJ ni crocheter la même porte en même temps : verrou serveur sur la cible.
- Le premier vol garanti du tutoriel est géré par joueur.
- Déconnexion pendant une action : l'action est annulée proprement ; une arrestation en cours s'applique à la reconnexion (à valider).
