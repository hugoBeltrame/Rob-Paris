# Économie : simulation

Produit par `perl tools/economy.pl`, qui lit les valeurs de `scripts/ReplicatedStorage/Config`. Les tableaux datent du 2026-12-18.

**À lire avec prudence.** Les temps de trajet, le risque d'être vu et le risque d'arrestation sont des hypothèses, écrites en haut du script. Ils n'ont pas été mesurés en jeu. Les tableaux servent à comparer, pas à prédire un gain exact. Les trois profils réussissent 50 %, 70 % et 90 % de leurs mini-jeux.

## Valeur moyenne du butin

| Source | Valeur moyenne |
|---|---|
| passerby_modest | 33 € |
| passerby_student | 35 € |
| passerby_tourist | 42 € |
| passerby_wealthy | 62 € |
| lch_house_modest | 111 € |
| default_container | 75 € |

## Gains par minute avec attente (une seule maison, une seule caisse)

| Activité | débutant | moyen | habile |
|---|---|---|---|
| Vol à la tire | 36 €, 13 XP | 60 €, 18 XP | 92 €, 24 XP |
| Cambriolage (1 maison) | 74 €, 16 XP | 80 €, 17 XP | 81 €, 18 XP |
| Supérette (1 caisse) | 26 €, 8 XP | 26 €, 8 XP | 27 €, 8 XP |

## Gains par minute hors attente (plusieurs maisons ou caisses)

| Activité | débutant | moyen | habile |
|---|---|---|---|
| Vol à la tire | 35 €, 13 XP | 59 €, 18 XP | 94 €, 24 XP |
| Cambriolage (1 maison) | 87 €, 20 XP | 91 €, 21 XP | 97 €, 22 XP |
| Supérette (1 caisse) | 35 €, 21 XP | 34 €, 21 XP | 35 €, 21 XP |

## Progression (vols, puis achats dès que possible, 2000 parties)

| Étape | débutant | moyen | habile |
|---|---|---|---|
| Kit de crochetage | 7 actions, 3 min | 5 actions, 2 min | 4 actions, 2 min |
| Niveau 3 | 17 actions, 12 min | 13 actions, 9 min | 10 actions, 8 min |
| Pistolet factice | 17 actions, 12 min | 13 actions, 9 min | 10 actions, 8 min |
| Sacoche moyenne | 18 actions, 13 min | 14 actions, 10 min | 11 actions, 8 min |

## Ce qu'on voit

- Le kit est payé en 2 à 3 minutes. Le niveau 3 et le pistolet arrivent en 8 à 12 minutes.
- Pour un joueur moyen, une maison rapporte environ 1,5 fois le vol à la tire. Pour un joueur très habile, les deux se valent ; pour un débutant, la maison est nettement meilleure.
- La supérette donne beaucoup d'un coup (260 €), mais peu par minute : la caisse ferme 5 minutes et la police arrive.

## Appliqué

- Maisons : deux nouveaux objets, ordinateur portable (140 €) et objet de collection (120 €). `lch_house_modest` passe de 44 à 111 € en moyenne par objet, `default_container` de 34 à 75 €.
- Un tir à blanc ajoute un seul cran de recherche (`Config.Wanted.Steps.shot`).

## À vérifier en jeu

- Les trois objets d'une maison doivent être accessibles. Dans `bld_lch_house_01`, `loot_lch_house_01_b` est coincé dans le lit : la maison ne rapporte que deux objets.
- Les temps réels de trajet et les chances d'arrestation, pour remplacer les hypothèses du script.
