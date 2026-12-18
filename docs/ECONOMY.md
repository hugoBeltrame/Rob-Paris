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
| lch_house_modest | 44 € |

## Gains par minute avec attente (une seule maison, une seule caisse)

| Activité | débutant | moyen | habile |
|---|---|---|---|
| Vol à la tire | 36 €, 13 XP | 60 €, 18 XP | 92 €, 24 XP |
| Cambriolage (1 maison) | 33 €, 16 XP | 35 €, 17 XP | 36 €, 18 XP |
| Supérette (1 caisse) | 26 €, 8 XP | 26 €, 8 XP | 27 €, 8 XP |

## Gains par minute hors attente (plusieurs maisons ou caisses)

| Activité | débutant | moyen | habile |
|---|---|---|---|
| Vol à la tire | 35 €, 13 XP | 59 €, 18 XP | 94 €, 24 XP |
| Cambriolage (1 maison) | 39 €, 20 XP | 41 €, 21 XP | 43 €, 22 XP |
| Supérette (1 caisse) | 35 €, 21 XP | 34 €, 21 XP | 35 €, 21 XP |

## Progression (vols, puis achats dès que possible, 2000 parties)

| Étape | débutant | moyen | habile |
|---|---|---|---|
| Kit de crochetage | 7 actions, 3 min | 5 actions, 2 min | 4 actions, 2 min |
| Niveau 3 | 17 actions, 12 min | 13 actions, 9 min | 10 actions, 8 min |
| Pistolet factice | 18 actions, 13 min | 13 actions, 10 min | 11 actions, 8 min |
| Sacoche moyenne | 23 actions, 17 min | 17 actions, 14 min | 14 actions, 12 min |

## Ce qu'on voit

- Le début est rapide : le kit est payé en 2 à 3 minutes, le niveau 3 et le pistolet arrivent en 8 à 13 minutes.
- Le vol à la tire rapporte le plus par minute, même à un joueur moyen. La maison rapporte moins, alors qu'elle demande un kit et plus de risque.
- La supérette donne beaucoup d'un coup (260 €), mais peu par minute : la caisse ferme 5 minutes et la police arrive. Elle n'est pas trop forte avec ces hypothèses.

## Propositions, non appliquées

À décider par Hugo et Colin, après une mesure en jeu :

1. Rendre la maison plus rentable : un quatrième objet par maison, ou plus de bijoux et de petits appareils dans `lch_house_modest`.
2. Ralentir un peu le vol à la tire : attendre plus longtemps avant de revoler la même personne, ou moins de passants aisés dans le premier quartier.
3. Ne pas toucher à la supérette pour l'instant.

## Appliqué

- Un tir à blanc ajoute un seul cran de recherche (`Config.Wanted.Steps.shot`). Avant, deux tirs suffisaient pour atteindre le maximum.
