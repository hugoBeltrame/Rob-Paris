# Roadmap

Phases reprises du CLAUDE.md §15, adaptées à Roblox Studio et au multijoueur. Chaque phase se termine par une version testable dans Studio (serveur local à 2 joueurs minimum).

## Phase 0 — Cadrage commun (en cours)

- [x] Moteur, mode de jeu, vue, plateformes (voir DECISIONS.md D1 à D4)
- [x] Outillage : Studio seul + Team Create (D7)
- [ ] Plan de carte déposé par Colin dans `docs/map/`
- [ ] Liste des monuments et schéma des axes et stations, à valider
- [ ] Contrats carte ↔ gameplay validés par les deux (INTERFACES.md)
- [ ] Répartition des premières tâches (TASKS.md)

**Critère de sortie :** INTERFACES.md v1 validé par Hugo et Colin, et place Team Create partagée entre les deux.

## Phase 1 — Prototype jouable en parallèle

- Colin : blockout de La Chapelle (rues, limites, première maison et son intérieur, ruelle du receleur, boutique de matériel), avec les points d'intégration nommés selon INTERFACES.md.
- Hugo : contrôleur 3e personne par défaut de Roblox, système d'interaction, passants simples, mini-jeu de vol, sacoche, receleur, argent, achat du kit, mini-jeu de crochetage. Tout est validé côté serveur.
- En attendant le blockout de Colin, le gameplay est testé sur une **scène de test** avec des marqueurs placeholder qui respectent les mêmes contrats.

**Critère de sortie :** le trajet complet du tutoriel est jouable avec des assets temporaires, à 2 joueurs sur un serveur local, sans double gain.

## Phase 2 — Tutoriel et boucle complète

Tutoriel guidé, cambriolage avec habitants, mini-carte et GPS, première police, arrestation, prison provisoire, ATM, sauvegarde DataStore et tests de reprise.

## Phase 3 — Second quartier et progression

Axes vérifiés, transition de quartier, supérettes, niveaux, économie, métro, contrôles, réapparition depuis la prison.

## Phase 4 — Carte et contenus avancés

Monuments validés (Blender après autorisation), intérieurs, stations, bijouteries et banques fictives.

## Phase 5 — Polissage et performance

Animations avancées, équilibrage, optimisation mobile, accessibilité. Audio seulement après autorisation.
