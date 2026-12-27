# Plan de la carte — Paris

> Responsable : Colin (carte). Rédigé par le Claude de Colin.
> Statut : **proposition v0**. Les choix marqués « Colin » sont validés. Le reste est à valider avec Hugo.
> Image source : [`docs/map/plan.png`](map/plan.png) (plan conceptuel, non navigationnel).

## 1. Décisions de Colin (2026-12-18)

| # | Décision |
|---|---|
| C1 | Style graphique **réaliste** |
| C2 | Barbès → Arc de Triomphe : **environ 5 minutes** de déplacement |
| C3 | Les intérieurs sont **dans le bâtiment même** (pas de zone à part ni de téléportation) |
| C4 | **Tous les monuments** et **toutes les boutiques** sont ouverts, plus **quelques immeubles résidentiels** |
| C5 | **Tous les monuments du plan** sont produits ; l'ordre est libre |
| C7 | **Catacombes** ajoutées à Denfert-Rochereau (2026-12-18) |
| C8 | Schéma des routes validé : 46 nœuds, 21 axes (remplacé par le plan A, C11) |
| C9 | Tour Eiffel – Trocadéro (centre du parvis) à la **vraie distance : 672 m, soit 2 400 studs**, au lieu de 222 m dans le schéma C8 (2026-12-24). À 222 m, le palais chevauchait la Tour et la route d'Iéna. Distances et temps du Trocadéro plus bas à recalculer. Nœuds déplacés (X, Z en studs) : `road_trocadero` (-3346,1 ; -378,4) → (-4487,4 ; -1512,4) ; `road_iena` (-2703,3 ; -657,2) → (-3841,2 ; -2380,7), pour que l'avenue d'Iéna ne traverse plus les jardins |
| C10 | Concorde – Madeleine à la **vraie distance : 510 m, soit environ 1 820 studs**, au lieu de 213 m dans le schéma C8 (2026-12-24). À 213 m et à taille réelle, la Madeleine tombait dans les hôtels de la Concorde |
| C11 | **Plan d'ensemble A** (2026-12-24) : même échelle qu'avant, lieux écartés pour qu'aucun monument ne se chevauche. Barbès, La Chapelle et la Santé ne bougent pas. Détail dans « Plan d'ensemble A » ci-dessous |
| C6 | Spawn devant la station **Barbès-Rochechouart** ; le tutoriel se déroule **boulevard de la Chapelle** |

### Points encore ouverts

- C2 : 5 minutes **en courant** ou **en marchant** ? Le calcul ci-dessous suppose la course (24 studs/s). Si c'est la marche (16 studs/s, vitesse Roblox par défaut), la carte devient 1,5 fois plus petite.
- Échelle 1 stud ≈ 0,28 m (brouillon INTERFACES.md de Hugo) : supposée acceptée, à confirmer.

## Plan d'ensemble A (validé le 2026-12-24)

![Schéma précédent à gauche, plan A à droite](map/plan_ensemble_A.png)

Les bâtiments sont à taille réelle et les distances entre lieux sont compressées. Avec l'ancien schéma, 8 paires de monuments se chevauchaient. Le plan A les écarte sans agrandir la carte (environ 10 500 x 8 800 studs).

- **Barbès → Arc de Triomphe : 6 min 30 à 16 studs/s** (vitesse par défaut de Roblox). L'objectif C2 de 5 minutes demande une vitesse d'environ 21 studs/s, à voir avec le gameplay.
- Limites connues : Seine étroite entre Louvre et Orsay et entre Châtelet et Notre-Dame, Champs-Élysées raccourcis, environ 12 hectares d'immeubles voisins à couper, directions entre voisins faussées jusqu'à environ 50 degrés.
- Les tableaux de distances plus bas datent de l'ancien schéma.

Données complètes : [`map/schema_routes.json`](map/schema_routes.json) (47 nœuds, 22 axes, tous reliés). Deux liaisons réelles qui manquaient y sont ajoutées : boulevard de la Chapelle (Barbès – La Chapelle) et boulevard de Magenta jusqu'à Barbès.

Points déplacés (X ; Z en studs, nord = Z négatif) :

| Lieu | Avant | Plan A |
|---|---|---|
| Concorde | 92 ; -781 | -70 ; -879 |
| Madeleine | 899 ; -2415 | 737 ; -2512 |
| Opéra | 1153 ; -1772 | 1614 ; -2724 |
| Palais-Royal / Louvre | 1643 ; -301 | 2046 ; -552 |
| Châtelet | 2725 ; 334 | 3048 ; 358 |
| Notre-Dame | 3020 ; 1171 | 3083 ; 1329 |
| Orsay | 643 ; 86 | 113 ; 249 |
| Invalides | -795 ; 783 | -1298 ; 2269 |
| Clemenceau | -642 ; -1091 | -727 ; -1101 |
| Sacré-Cœur | 2327 ; -4049 | 2234 ; -4111 |
| Denfert | 1235 ; 4129 | 1140 ; 4150 |
| Port-Royal | 1755 ; 3231 | 1784 ; 3181 |

## 2. Échelle et compression

- **Bâtiments, monuments, rues et trottoirs : échelle 1:1** (1 stud ≈ 0,28 m). Style réaliste oblige : une tour Eiffel de 330 m fait environ 1 180 studs.
- **Distances entre quartiers : compressées** en retirant des pâtés de maisons, jamais en rétrécissant les bâtiments. Orientation et ordre des connexions réelles conservés (CLAUDE.md §3.1).
- Trajet réel Barbès → Étoile par les boulevards : environ 5,2 km (vol d'oiseau × 1,25).
- Cible : 5 min à 24 studs/s = 7 200 studs ≈ 2,0 km en jeu. **Facteur de compression ≈ 0,39** (environ 1 : 2,6).
- Emprise totale des lieux du plan : environ 6 × 6 km réels → **environ 8 300 × 8 200 studs**, soit environ 10 000 × 10 000 studs avec les bords. Faisable sur Roblox avec `StreamingEnabled` et le monde centré sur l'origine.
- Problème connu : à 1:1, le Champ-de-Mars (780 m) ou la Concorde occupent beaucoup de place dans une ville compressée. Proposition : garder les monuments à 1:1, réduire les espaces vides autour (jardins, esplanades) d'environ 40 %. À valider.

## 3. Distances depuis le spawn (Barbès)

Coordonnées réelles approximatives, trajet = vol d'oiseau × 1,25. Temps à 16 studs/s (marche) et 24 studs/s (course).

| Lieu | Trajet réel | Studs en jeu | Marche | Course |
|---|---|---|---|---|
| La Chapelle | 0.9 km | 1,312 | 1.4 min | 0.9 min |
| Anvers | 0.5 km | 731 | 0.8 min | 0.5 min |
| Sacré-Cœur | 0.7 km | 1,005 | 1.0 min | 0.7 min |
| Abbesses | 1.0 km | 1,438 | 1.5 min | 1.0 min |
| Pigalle | 1.2 km | 1,611 | 1.7 min | 1.1 min |
| Blanche | 1.6 km | 2,182 | 2.3 min | 1.5 min |
| Moulin Rouge | 1.6 km | 2,221 | 2.3 min | 1.5 min |
| Arc de Triomphe | 5.2 km | 7,200 | 7.5 min | 5.0 min |
| Trocadéro | 6.4 km | 8,842 | 9.2 min | 6.1 min |
| Tour Eiffel | 6.2 km | 8,530 | 8.9 min | 5.9 min |
| Bir-Hakeim | 6.9 km | 9,570 | 10.0 min | 6.6 min |
| Grand Palais | 4.2 km | 5,813 | 6.1 min | 4.0 min |
| Concorde | 3.6 km | 5,024 | 5.2 min | 3.5 min |
| Opéra Garnier | 2.3 km | 3,223 | 3.4 min | 2.2 min |
| Louvre | 3.4 km | 4,694 | 4.9 min | 3.3 min |
| Châtelet | 3.5 km | 4,841 | 5.0 min | 3.4 min |
| Notre-Dame | 4.3 km | 5,902 | 6.1 min | 4.1 min |
| Saint-Michel | 4.2 km | 5,851 | 6.1 min | 4.1 min |
| République | 2.6 km | 3,604 | 3.8 min | 2.5 min |
| Bastille | 4.6 km | 6,360 | 6.6 min | 4.4 min |
| Invalides | 5.2 km | 7,263 | 7.6 min | 5.0 min |
| Musée d'Orsay | 3.9 km | 5,422 | 5.6 min | 3.8 min |
| Panthéon | 5.2 km | 7,217 | 7.5 min | 5.0 min |
| Tour Montparnasse | 6.3 km | 8,735 | 9.1 min | 6.1 min |
| Denfert-Rochereau | 7.1 km | 9,811 | 10.2 min | 6.8 min |
| Prison de la Santé | 7.0 km | 9,691 | 10.1 min | 6.7 min |

## 4. Monuments et lieux (tous à produire, C5)

Intérieur : « public » = intérieur inspiré des espaces publics réels ; « fictif » = intérieur inventé pour le jeu (zones non publiques ou sensibles).

| # | Lieu | Quartier | Intérêt de jeu | Intérieur | Station |
|---|---|---|---|---|---|
| 1 | Barbès (spawn) et boulevard de la Chapelle | La Chapelle / Goutte d'Or | Spawn, tutoriel, receleur, vendeur | Boutiques, quelques logements | Barbès-Rochechouart (2, 4), La Chapelle (2) |
| 2 | Basilique du Sacré-Cœur | Montmartre | Repère visuel nord, foule de touristes | Public (nef) | Anvers (2), Abbesses (12) |
| 3 | Moulin Rouge | Pigalle | Repère, boulevard animé | Fictif (salle de spectacle) | Blanche (2) |
| 4 | Opéra Garnier | Opéra | Quartier aisé, grands magasins | Public (grand escalier, foyer) | Opéra (8) |
| 5 | Arc de Triomphe | Étoile | Rond-point, départ des Champs-Élysées | Public (salle, terrasse) | Charles de Gaulle–Étoile (1, 2, 6) |
| 6 | Avenue des Champs-Élysées | 8e | Axe majeur, boutiques de luxe (stade avancé) | Boutiques fictives | Étoile, Concorde |
| 7 | Grand Palais | 8e | Repère, événements | Public (nef verrière) | Concorde (proche) |
| 8 | Place de la Concorde (obélisque) | 8e | Carrefour central, nœud de métro | Extérieur | Concorde (1, 8, 12) |
| 9 | Trocadéro | 16e | Vue sur la tour Eiffel | Public (esplanade, Palais de Chaillot) | Trocadéro (6) |
| 10 | Tour Eiffel et Champ-de-Mars | 7e | Repère principal, touristes | Public (piliers, étages) | Bir-Hakeim (6) |
| 11 | Les Invalides | 7e | Quartier aisé, esplanade | Public (dôme) | Invalides (8) |
| 12 | Musée d'Orsay | 7e | Repère sur la Seine | Public (nef) | Solférino (12) |
| 13 | Musée du Louvre | 1er | Pyramide, cour Napoléon | Public (hall de la pyramide), salles fictives | Palais-Royal–Musée du Louvre (1) — à ajouter |
| 14 | Châtelet | 1er | Nœud de métro, commerces | Boutiques | Châtelet (1, 4) |
| 15 | Notre-Dame | Île de la Cité | Repère central | Public (nef) | Cité (4) |
| 16 | Saint-Michel | Quartier latin | Fontaine, rues commerçantes | Boutiques | Saint-Michel (4) |
| 17 | Panthéon | Quartier latin | Repère sud-est | Public (nef, crypte) | Saint-Michel (assez loin) |
| 18 | République | 3e / 10e / 11e | Grande place | Extérieur | République (8) |
| 19 | Place de la Bastille | 11e / 12e | Colonne de Juillet, extrémité est | Extérieur | Bastille (1, 8) |
| 20 | Tour Montparnasse | 14e / 15e | Repère sud, gratte-ciel | Fictif (hall, terrasse) | Montparnasse-Bienvenüe (4, 6, 12) |
| 21 | Denfert-Rochereau | 14e | Lion de Belfort, extrémité sud | Extérieur | Denfert-Rochereau (4, 6) |
| 21b | Catacombes de Paris | 14e | Pavillon d'entrée place Denfert-Rochereau, galeries de l'ossuaire | Public (parcours de visite), aucun tunnel non public | Denfert-Rochereau (4, 6) |
| 22 | **Prison de la Santé** | 14e | Arrestation et détention (obligatoire) | **Fictif** (aucun plan réel) | Saint-Jacques (6) — à ajouter |

## 5. Métro jouable

Seules les stations utiles sont gardées. Les stations réelles intermédiaires sont omises, **mais l'ordre réel est conservé** sur chaque ligne.

| Ligne | Stations dans le jeu (ordre réel) | Écart avec le plan |
|---|---|---|
| 1 | Charles de Gaulle–Étoile – Concorde – Palais-Royal–Musée du Louvre – Châtelet – Bastille | Ajout de la station du Louvre |
| 2 | Charles de Gaulle–Étoile – Blanche – **Pigalle** – Anvers – Barbès-Rochechouart – La Chapelle | Pigalle est aussi sur la ligne 2 en réalité |
| 4 | Barbès-Rochechouart – Châtelet – Cité – Saint-Michel – Montparnasse-Bienvenüe – Denfert-Rochereau | Conforme |
| 6 | Charles de Gaulle–Étoile – Trocadéro – Bir-Hakeim – Montparnasse-Bienvenüe – Denfert-Rochereau – **Saint-Jacques** | Ajout de Saint-Jacques pour la Santé |
| 8 | Invalides – Concorde – Opéra – République – Bastille | Conforme |
| 12 | Abbesses – Pigalle – Concorde – Solférino – Montparnasse-Bienvenüe | Conforme |

Corrections de libellés du plan : « Abhesrds » → Abbesses, « Trour Eiffel » → Tour Eiffel, « Arc de Triomphe » (station) → Charles de Gaulle–Étoile.
**À vérifier** sur une source officielle (plan RATP) avant de figer : ordre des stations et correspondances.

## 6. Axes routiers (premier jet, à vérifier)

| Axe | Relie |
|---|---|
| Boulevard de la Chapelle / boulevard de Rochechouart / boulevard de Clichy | La Chapelle – Barbès – Anvers – Pigalle – Blanche |
| Avenue de Wagram ou boulevards de Courcelles / Batignolles | Blanche – Étoile (à choisir) |
| Avenue des Champs-Élysées | Étoile – Concorde |
| Rue de Rivoli | Concorde – Louvre – Châtelet – Bastille |
| Boulevard de Magenta et boulevard de Sébastopol | Barbès – République / Châtelet |
| Avenue de l'Opéra / rue de la Paix | Opéra – Louvre |
| Quais de la Seine | Trocadéro – Orsay – Notre-Dame |
| Boulevard Saint-Michel | Saint-Michel – Panthéon – Denfert |
| Boulevard du Montparnasse / boulevard Arago | Montparnasse – Denfert – la Santé |
| Avenue Kléber / avenue d'Iéna | Étoile – Trocadéro |
| Boulevard Voltaire ou boulevard Beaumarchais | République – Bastille |

Prochaine étape : vérifier chaque axe sur OpenStreetMap, puis dessiner le schéma routier compressé (graphe `RoadNode`).

## 7. Accessibilité des bâtiments (C4)

- **Ouverts** : les 22 lieux ci-dessus (intérieurs publics ou fictifs), toutes les boutiques, quelques immeubles résidentiels par quartier.
- **Fermés** : les autres immeubles (façades détaillées, portes non interactives).
- Intérieurs dans le bâtiment même (C3) : prévoir `StreamingEnabled`, des modèles d'intérieur en `Atomic`/`Persistent` selon les besoins, et des LOD sur les monuments pour tenir le budget mobile.

## 8. Ordre de production proposé

1. Blockout Barbès – La Chapelle (spawn, tutoriel, receleur, vendeur, première maison). Bloque le gameplay de Hugo.
2. Blockout de la prison de la Santé (arrestation).
3. Schéma routier complet en blockout (graphe des routes, toutes les places en volumes simples).
4. Monuments un par un dans Blender, après feu vert de Colin (CLAUDE.md §3.4) : fiche, 10 références, blockout validé, modèle, LOD, export.

## 9. Outils

- Place Team Create : **rob-paris** (titre affiché dans Studio : « Lieu de princesse_hugo : 12182026_1 », placeId 125506677599466). Confirmée par Colin.
- MCP Roblox Studio : connecté sur le Mac de Colin. MCP Blender : pas encore installé.
- Aucun travail audio.
