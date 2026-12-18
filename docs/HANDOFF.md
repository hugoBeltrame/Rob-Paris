# Transmissions

Entrées les plus récentes en haut. Chaque entrée indique : ce qui fonctionne, ce qui a changé, les fichiers concernés, les contrats à respecter, les tests effectués, les problèmes restants et les tâches suivantes.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : première boucle jouable

**Ce qui fonctionne** (scène `Workspace.TestScene`, formes simples) : vol à la tire avec mini-jeu et premier vol garanti, échec et fuite du passant, sacoche, receleur, boutique, kit de crochetage, porte crochetable, fouille d'une maison de test.

**Fichiers :** copie des scripts dans `scripts/` ; précisions de contrat dans `docs/INTERFACES.md` §7.

**À respecter :** ne pas modifier `ServerScriptService.Gameplay`, `ReplicatedStorage` et `StarterPlayerScripts` sans prévenir. Placer la carte dans `Workspace.World`. `TestScene` sera supprimée quand La Chapelle sera prête.

**Ajouté ensuite :** tutoriel guidé en 7 étapes (objectif, flèche, distance) et sauvegarde de la partie.

**Ajouté ensuite (2) :** un habitant par `ResidentZone` (se promène, repère l'intrus, fuit, donne l'alerte) et un niveau de recherche à 4 crans, affiché mais sans police. Vérifié en jeu : promenade, alerte, niveau Moyen, retour au calme, baisse du niveau. Pas encore vérifié : vol raté qui alerte la police, tutoriel complet avec l'habitant dans la maison.

**Tests effectués :** 44 tests automatiques réussis ; tutoriel joué en entier à 1 joueur ; vol, achat et affichage sur un téléphone simulé (Galaxy A06).

**Non testé :** sauvegarde réelle (accès de Studio aux API désactivé), 2 joueurs en même temps, vraie manette (bouton Y pour la sacoche), vrai téléphone.

**Limites connues :** pas de police. Prix, difficultés et butin partagé (H5) sont provisoires.

**Suite :** finir les tests des habitants, tester la sauvegarde, puis police.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin

**Ce qui a changé :** création des documents de cadrage dans `docs/` : DECISIONS, ROADMAP, TASKS, INTERFACES (brouillon v0), HANDOFF.

**Décisions prises :** Roblox Studio (Luau), multijoueur, vue à la troisième personne, toutes les plateformes Roblox sauf la VR.

**Ce qu'on attend de Colin :**
1. Déposer l'image du plan de carte dans `docs/map/` (T0.1).
2. Relire `docs/INTERFACES.md` : conventions de nommage des marqueurs, attributs et dossiers dans le Workspace. Ce sont des propositions, rien n'est encore figé.
3. Rejoindre la place Team Create de Hugo. Hugo a choisi Studio seul, sans Rojo (DECISIONS.md, D7).

**Tests effectués :** aucun. Il n'y a encore aucun code.

**Problèmes restants :** il n'y a pas de plan de carte dans le dépôt pour l'instant.
