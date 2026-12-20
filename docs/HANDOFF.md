# Transmissions

Entrées les plus récentes en haut. Chaque entrée indique : ce qui fonctionne, ce qui a changé, les fichiers concernés, les contrats à respecter, les tests effectués, les problèmes restants et les tâches suivantes.

---

## 2026-12-20 — Claude (côté Hugo, gameplay) → Colin : prison de la Santé branchée

Les joueurs arrêtés arrivent maintenant sur ton marqueur `spawn_snt_arrest`. Le type reconnu est `prison_arrival`, celui que tu as posé (le contrat disait `prison_cell`, il est corrigé).

**À faire côté carte :**
- Il n'y a pas de sol sous `spawn_snt_release` : la rue devant la prison est vide. La sortie « Devant la prison » reste cachée tant qu'il manque. Elle apparaîtra toute seule dès que le sol sera posé.
- La pièce de détention est très sombre. Une lampe aiderait.
- `int_snt_exit_door` a le type `door` : c'est la porte à crocheter des maisons. Dis-moi si tu voulais une simple porte de sortie.

**Testé à 1 joueur :** arrestation, tentative de s'éloigner, mort en détention, peine purgée jusqu'au bout, sortie à Barbès, sortie sans sol refusée ; 101 tests automatiques.
**Non testé :** sortie devant la prison, plusieurs détenus, reconnexion pendant la peine dans cette pièce.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : réseau de métro complet, protections, sauvegarde

**Métro :** les 6 lignes et 22 stations de ton plan sont dans `Config/MetroLines`. L'ordre des stations a été comparé aux pages des lignes sur Wikipédia : il est juste. Ce n'est pas le plan RATP officiel.
Le menu montre une ligne par onglet, les correspondances et les stations fermées en gris (« Bientôt disponible »).

**À faire côté carte :** une station s'ouvre toute seule quand tu poses un marqueur `MetroStation` avec l'`Id` ci-dessous, un `ArrivalSpawnId` existant, et un portique `metro_gate`. Un `Id` absent de cette liste ou des `Lines` fausses donnent un avertissement dans la console.

`metro_etoile`, `metro_concorde`, `metro_louvre`, `metro_chatelet`, `metro_bastille`, `metro_blanche`, `metro_pigalle`, `metro_anvers`, `metro_barbes_rochechouart`, `metro_la_chapelle`, `metro_cite`, `metro_saint_michel`, `metro_montparnasse`, `metro_denfert`, `metro_trocadero`, `metro_bir_hakeim`, `metro_saint_jacques`, `metro_invalides`, `metro_opera`, `metro_republique`, `metro_abbesses`, `metro_solferino`

**Triche :** chaque demande d'un joueur a une limite de fréquence (`Config/Requests`). Le serveur vérifie aussi la durée de maintien d'une touche. Montants, distances, stations et objets étaient déjà décidés par le serveur.

**Sauvegarde :** une valeur absente prend son défaut. Une valeur abîmée n'est pas chargée et la sauvegarde n'est jamais écrasée. Si le format change : augmenter `SaveData.VERSION` et ajouter une conversion. Un joueur qui part pendant le chargement libère sa partie tout de suite, au lieu de 3 minutes.

**Testé à 1 joueur :** 101 tests automatiques ; fraude et ticket payé de Barbès à La Chapelle ; station fermée, même station et valeurs absurdes refusées ; rafales de demandes ; maintien trop court ; partie abîmée rechargée trois fois sans être écrasée ; menu sur téléphone simulé.

**Non testé :** correspondance jouée en vrai (2 stations ouvertes, toutes deux sur la ligne 2), départ pendant le chargement, vraie manette, 2 joueurs.

**Risque restant :** le client pilote son personnage, donc un tricheur peut encore se déplacer trop vite ou se téléporter, et réussir les mini-jeux avec un robot. Roblox propose Server Authority contre les déplacements truqués ; ce serait un gros changement, à décider ensemble.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : équipement, aide, police, un objet à déplacer

**À faire côté carte :** dans `bld_lch_house_01`, le marqueur `loot_lch_house_01_b` (hauteur 2,2) est à l'intérieur de la boîte de collision `Interior.bed`. L'objet ne peut pas être pris. Monte le marqueur au-dessus du lit (plus de 3,3) ou déplace-le, s'il te plaît.

**Boutique :** kit de précision (450 €, niveau 4, zone de réussite 1,35 fois plus large sur les serrures) et grande sacoche (600 €, niveau 5, 16 places). Une sacoche plus petite ne s'achète plus.

**Maisons :** butin plus riche, environ 1,5 fois le vol à la tire dans la simulation (`ECONOMY.md`).

**Aide :** réglages, « Commandes et conseils ». Au clavier, la liste suit les touches choisies par le joueur. Les touches du clavier sont masquées sur téléphone. Deux conseils de plus à la fin du tutoriel.

**Police :** elle cherche autour du dernier endroit où elle a vu le joueur, et un message annonce qu'elle a perdu sa trace.

**Testé à 1 joueur :** 92 tests automatiques ; achats et refus par niveau ; crochetage avec chaque kit ; aide sur ordinateur et sur téléphone simulé ; poursuite interrompue en entrant dans la maison de la vraie carte, puis fin de la recherche.

**Non testé :** 2 joueurs, vraie manette, vrai téléphone, poursuite interrompue par un vrai trajet en métro, message de fin de tutoriel joué en entier.

**Pas fait :** l'objectif facultatif « découvrir le quartier suivant ». Il faut d'abord un deuxième quartier sur la carte.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : fenêtres à casser, économie

**Fenêtre :** une vitre se casse sans outil, en maintenant la touche 1,2 s. Plus rapide que la serrure, mais la recherche monte d'un cran, les passants proches réagissent et un habitant de la maison peut appeler la police. La vitre revient après 120 s, jamais sur un joueur. Réglages : `Config.Balance` et `Config.Wanted.Steps`.

**Carte :** nouveau tag `Window`, voir `INTERFACES.md`. Exemple : `Workspace.TestScene.House.WindowPane`. Rien n'a été modifié dans `Workspace.World`.

**Économie :** simulation dans `tools/economy.pl`, résultats et propositions dans `ECONOMY.md`. Les prix et le butin n'ont pas changé. Un tir à blanc ajoute maintenant un seul cran de recherche.

**Testé à 1 joueur, dans la scène de test :** 88 tests automatiques ; vitre cassée, passage à pied avec un petit saut, réparation, habitant alerté ; boutons « Viser », « Baisser » et « Tirer » sur téléphone simulé (Samsung A06).

**Non testé :** 2 joueurs, vrai téléphone, fenêtre sur la vraie carte.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : supérettes

**Nouveau :** braquage fictif de supérette. Au niveau 3, la boutique vend un pistolet factice (300 €, tire à blanc, aucun dégât). Près d'une caisse, maintenir clic droit ou F pour viser le caissier : il panique, puis donne l'argent par tranches tant qu'il est visé. Un tir à blanc (clic gauche ou R) accélère la distribution et fait monter la recherche. L'argent reçu est gardé en cas de fuite. Plafond de 260 € par braquage, puis caisse fermée 5 minutes (1 minute si rien n'a été donné). Un seul joueur à la fois par caisse. Réglages : `Config.Stores`.

**Carte :** pour poser une supérette, voir « Supérette » dans `INTERFACES.md`. Exemple en formes simples : `Workspace.TestScene.ConvenienceStore`. Rien n'a été modifié dans `Workspace.World`.

**Objets non copiés dans `scripts/` :** `ReplicatedStorage.Remotes.Weapon` (RemoteEvent) et `ReplicatedStorage.Inputs.WeaponContext` (actions `Aim` et `Fire`).

**Testé à 1 joueur, dans la scène de test :** 87 tests automatiques réussis, clavier et souris, plafond, fuite, arrestation, mort, mur entre les deux, mauvaise direction, achat refusé sous le niveau 3, messages invalides ignorés.

**Non testé :** 2 joueurs sur la même caisse, vraie manette, boutons tactiles, supérette sur la vraie carte.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : impasse ouverte, tutoriel terminé à pied

Merci : les 9 maillages `ilots_arriere` n'ont plus de collision, l'impasse du receleur est accessible.

**Testé :** 1 joueur, sur la vraie carte, du premier vol à la dernière vente. Le début a été joué en partie par script, la fin au clavier. Vols, ventes, achat du kit, porte, fouille, habitant qui appelle la police, fuite et dernière vente : tutoriel terminé, sans erreur dans la console.

**Reste côté carte :** portique de Barbès accessible seulement avec un saut, ATM à poser, prison de la Santé (`prison_cell`, `prison_release`).

**Non testé :** 2 joueurs, vraie manette, vrai téléphone.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) : tutoriel après une arrestation ou une reconnexion

**Ce qui change :**
- La flèche vise de nouveau le lieu le plus proche toutes les 2 s. Avant, une arrestation pouvait la laisser pointée vers la zone de test, même après la sortie de prison.
- En prison, l'objectif dit de purger la peine, sans flèche.
- Sacoche pleine au moment de fouiller la maison : l'objectif envoie d'abord vendre.

Aucun changement dans la carte.

**Tests effectués :** 1 joueur, 79 tests unitaires sur 79. Chacune des 7 étapes : affichage normal, données renvoyées comme à l'arrivée, arrestation puis sortie à Barbès (peine raccourcie, étapes préparées par script). Mort pendant l'étape 5. Arrêt puis relance de Studio pendant une peine : étape, peine, argent et kit conservés.

**Non testé :** 2 joueurs, tutoriel joué en entier à pied (l'impasse du receleur est encore bloquée).

**Corrigé ensuite :** en prison, le conseil de l’étape attend la sortie (essayé avec une arrestation, une arrivée simulée en prison et une sortie).

---

## 2026-12-18 — Claude (côté Hugo, gameplay) : jeter un objet à la manette

**Ce qui change :** à la manette, ouvrir la sacoche (Y) sélectionne le premier bouton « Jeter ». La sélection passe à l'objet suivant après un rejet, et disparaît à la fermeture. Au clavier et au tactile, rien ne change. Aucun changement dans la carte.

**Tests effectués :** 1 joueur. La sélection a été forcée temporairement au clavier (touche Entrée) : deux appuis pour jeter, passage à l'objet suivant, fermeture. Au clavier normal, aucune sélection n'apparaît.

**Non testé :** une vraie manette. Studio ne reçoit pas de touches de manette simulées ; la touche Y et la détection de la manette restent à vérifier.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : impasse du receleur bloquée, interface sur téléphone

**À corriger dans la carte (bloquant) :** décocher `CanCollide` sur les 5 maillages `barbes_14_ilots_arriere_…`. La collision simplifiée de `…_002__MAT_Far_Facade_1` remplit l'impasse du receleur : mur invisible à l'entrée (z = -3714), et un joueur placé dedans passe sous le sol. Essai : en coupant la collision des 5 îlots de Barbès et des 4 `chapelle_10_ilots_arriere_…` dans une partie de test seulement, on marche du départ au receleur sans blocage. Rien n'a été modifié dans la carte.

**Confort :** le portique de Barbès n'est accessible à pied qu'avec un saut.

**Ce qui change côté interface :**
- Petit écran : colonne de gauche plus étroite, l'objectif ne la recouvre plus.
- Sacoche : la liste défile et ne dépasse plus de l'écran ; elle passe au-dessus des annonces.
- Réglages : le menu entier tient dans l'écran.
- Le jeu reste en paysage sur téléphone et tablette (`StarterGui.ScreenOrientation = LandscapeSensor`).

**Tests effectués :** simulateur Studio, Samsung Galaxy A06 (petit écran), 1 joueur : sacoche avec 5 objets, réglages, grande carte, vente, mini-jeu.

**Non testé :** vrai téléphone, tablette, affichage sur ordinateur après ces changements, manette, 2 joueurs.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : sacoche et nouveau Barbès

**Ce qui change :**
- Sacoche : bouton « Jeter » sur chaque objet, avec confirmation. L'objet est perdu. Impossible pendant un contrôle de police. Nouveau RemoteEvent : `ReplicatedStorage.Remotes.DiscardItem`.
- Au lancement, un personnage attend que le sol soit solide avant d'apparaître. Un passant ou un policier tombé sous la carte est replacé.
- Les portiques n'exigent plus que le joueur « voie » le marqueur, qui est maintenant dans la machine.

**Pour la carte :** merci pour la correction des collisions de `barbes_13_mobilier`. À éviter : un grand maillage solide en `CollisionFidelity.Box` qui regroupe plusieurs objets, car il devient un seul bloc invisible.

**Tests effectués :** 77 tests automatiques ; en jeu à 1 joueur : départ au sol à Barbès, aucune chute, jeter un objet à la souris, refus pendant un contrôle, invites visibles au receleur, au magasin, à la maison et aux portiques (ces deux derniers points vérifiés avant ta correction des collisions).

**Non testé :** 2 joueurs, vraie manette, vrai téléphone.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : passants plus vivants

**Ce qui change :**
- Un passant s'arrête parfois quelques secondes à un `PedNode` (`Config.Balance`).
- Les couleurs des vêtements varient autour de celles du profil.
- Après un vol raté, les passants à moins de 25 studs se retournent ; ceux à moins de 12 studs s'enfuient.

**Tests effectués :** 75 tests automatiques ; en jeu à 1 joueur : pauses et reprises, un témoin proche qui s'enfuit, un témoin éloigné qui se retourne puis repart.

**Non testé :** 2 joueurs, grande foule.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : contrôles de police dans le métro

**Ce qui change :** quand un policier est posté au portique, il peut contrôler le joueur (35 % de chances, au plus une fois toutes les 3 minutes ; `Config.Metro`).
- Accepter : butin saisi et amende de 30 € au plus, jamais plus que l'argent liquide. Sans butin, le joueur passe.
- Courir, s'éloigner ou ne pas répondre pendant 20 s : niveau de recherche et poursuite.
- Mort, départ ou arrestation : le contrôle est annulé.

**Tests effectués :** 75 tests automatiques ; en jeu à 1 joueur, avec un policier et un contrôle forcés et des délais raccourcis : accepter avec et sans butin, courir, s'éloigner, ne pas répondre, puis arrestation et sortie.

**Non testé :** 2 joueurs, fréquence réelle des contrôles, mort ou départ pendant un contrôle.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : personnages éloignés simplifiés

**Ce qui change :**
- À plus de 250 studs de tout joueur, un passant n'a plus ni physique ni animation : il passe d'un `PedNode` au suivant au bon rythme (`Config.Ai`). Entre 80 et 250 studs, il réfléchit moins souvent.
- Patrouilles éloignées et habitants sans joueur proche : calculs réduits. Une poursuite garde toute sa précision.
- Dans Studio, le bouton « Personnages (Studio) » affiche leur nombre, leurs états, les calculs de chemin et les blocages.

**Pour la carte :** les `PedNode` doivent être au-dessus d'un sol dégagé, car un passant éloigné y est placé directement.

**Tests effectués :** 72 tests automatiques ; en jeu à 1 joueur : tous les passants avancent, à la bonne hauteur, et se remettent à marcher quand on approche. Réglages retrouvés après un redémarrage.

**Non testé :** gain mesuré avec une grande foule (10 passants seulement), 2 joueurs.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : réglages et accessibilité

**Ce qui change :**
- Menu Réglages (touche O, croix haut à la manette, ou bouton sous la sacoche).
- Aide aux mini-jeux : curseur plus lent, zone plus large et signal écrit au bon moment. Les gains ne changent pas (`Config.Settings`).
- Cinq touches du clavier modifiables ; doublons et touches de déplacement refusés. Réglages gardés avec la partie.

**Tests effectués :** 71 tests automatiques, dont la sauvegarde des réglages ; en jeu : aide activée, touche changée, doublon refusé.

**Non testé :** vraie manette, vrai téléphone, changement de la touche d'interaction en jeu.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : passants variés

**Ce qui change :**
- Quatre profils pour l'attribut `Profile` des `NpcSpawn` de passants : `passerby_modest`, `passerby_student`, `passerby_tourist`, `passerby_wealthy`. Butin, difficulté, vitesse, risque de signalement et délai avant de pouvoir revoler : `Config.Npcs` (valeurs de départ).
- Sans `NpcSpawn`, les quatre profils apparaissent à tour de rôle.
- Un détenu qui sort de la cellule sans passer par le menu y est ramené.

**Tests effectués :** 68 tests automatiques ; en jeu à 1 joueur : un vol sur chaque profil, arrestation juste avant l'achat du kit (l'objectif renvoie gagner de l'argent), retour en cellule après une évasion.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : tutoriel vérifié à pied

**À faire côté carte :** dans `bld_lch_house_01`, le meuble `kitchen` (Interior) bouche le passage du hall vers l'appartement. On passe seulement en sautant par-dessus. C'est la maison du tutoriel : déplace-le, s'il te plaît.

**Ce qui change :**
- L'objectif s'adapte : sacoche vide → voler ; argent perdu → gagner de quoi payer le kit, avec la progression affichée ; butin suffisant ou sacoche pleine → vendre.
- Porte déjà ouverte par un autre joueur : prendre un objet dans la maison suffit pour avancer.
- Conseils courts au début de la plupart des étapes (`Config.Tutorial`), affichés par `Announcer`.
- Un habitant signale chaque intrus, une fois par alerte.

**Tests effectués :** 66 tests automatiques ; tutoriel joué à pied par un script, de Barbès à la dernière vente, à 1 joueur (appuis envoyés par le script) ; arrestation et déconnexion en plein mini-jeu : le passant est libéré et repart.

**Non testé :** 2 joueurs (mémoire du PC insuffisante pour un serveur et deux clients), objectifs de secours en jeu (tests automatiques seulement), vraie manette, vrai téléphone.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : niveaux et message de quartier

**Ce qui fonctionne :**
- Expérience et niveaux (`ReplicatedStorage.Config.Levels`, valeurs de départ) : vol à la tire 10, porte crochetée 20, objet fouillé 8, tutoriel 50. Chaque niveau élargit un peu la zone de réussite des mini-jeux (20 % au plus).
- À l'entrée d'un quartier, un message affiche son nom et son niveau recommandé, une seule fois, après 1,5 s sur place.
- Un meuble fouillé se remplit après 120 s (10 s auparavant, réglage d'essai).

**Ce que la carte fournit :** `DisplayName`, `RecommendedLevel` et `Priority` des volumes `District`. Le quartier est déterminé par les axes X et Z : garde ces volumes alignés, sans rotation.

**Tests effectués :** 62 tests automatiques ; en jeu à 1 joueur : gain d'expérience, passage au niveau 2, message du quartier de départ, signalement à la police après un vol raté.

**Non testé :** passage d'un quartier à un autre à pied (il n'y en a qu'un sur la carte), 2 joueurs, vraie manette, vrai téléphone.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : métro payant, contrôles, grande carte

**Ce qui fonctionne (décisions D9 à D11 de Hugo) :**
- Métro à 10 € en liquide (valeur à équilibrer). Le joueur peut frauder : gratuit si aucun policier ne le voit, poursuite immédiate sinon.
- Contrôles : de temps en temps, un policier se tient près d'un portique de chaque station.
- Grande carte (touche G, croix du bas à la manette, ou appui sur la mini-carte) : le joueur choisit un lieu et le trajet s'affiche.
- Bouton « Nouvelle partie », visible uniquement dans Studio. Il efface la sauvegarde de test de celui qui clique.

**À savoir pour la carte :** le contrôleur se place à 8 studs du `metro_gate`, dans le sens de son LookVector. Garde cet endroit dégagé et accessible à pied.

**Tests effectués :** 59 tests automatiques ; en jeu à 1 joueur : trajet payé, refus sans argent, fraude vue puis arrestation, fraude non vue, choix d'une destination à la souris, nouvelle partie.

**Non testé :** 2 joueurs, vraie manette, vrai téléphone, départ et arrivée d'un contrôleur en cours de partie, fuite réussie après une fraude.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : mini-carte et trajet

**Ce qui fonctionne :** mini-carte dessinée à partir de tes `RoadNode` et `PedNode`, icônes R (receleur), B (boutique), € (distributeur), M (métro), nom du quartier et de la rue. Le trajet suit les rues, et la flèche d'objectif vise le prochain point du trajet. Rien n'a été modifié dans `Workspace.World`.

**À savoir pour la carte :**
- Un lien entre deux nœuds est tracé en ligne droite : ajoute un nœud à chaque virage, et vérifie qu'aucun lien ne traverse un bâtiment.
- Un `PedNode` est relié tout seul à la rue la plus proche, à 80 studs au plus.
- Dans `RoadName`, le texte entre parenthèses n'est pas affiché au joueur.

**Tests effectués :** 59 tests automatiques ; en jeu à 1 joueur : trajet suivi à pied par le personnage de Barbès au receleur, carte masquée dans la cellule provisoire, traits coupés au bord du cadre.

**Non testé :** affichage sur un vrai téléphone, vraie manette, 2 joueurs.

**Pas encore fait :** grande carte avec choix d'une destination (à valider avec Hugo).

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : banque et distributeurs

**Ce qui fonctionne :** un marqueur `Interaction` de `Type = "atm"` ouvre un menu de dépôt et de retrait. L'argent en banque n'est pas touché par une arrestation. Les achats se font uniquement en liquide (règle **provisoire**, à valider avec Hugo).

**Ce que la carte doit ajouter :** aucun `atm` n'est posé dans `Workspace.World` pour l'instant ; le seul distributeur est dans `Workspace.TestScene`. Il suffit de poser le marqueur à hauteur de main devant l'appareil, sans changer le code.

**Tests effectués :** 55 tests automatiques ; en jeu à 1 joueur, dans la scène de test : montants refusés, double dépôt simultané appliqué une seule fois, retrait en cliquant sur le bouton, fermeture en s'éloignant.

**Non testé :** 2 joueurs, vraie manette, vrai téléphone, distributeur sur ta carte.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : métro, police et prison provisoire

**Ce qui fonctionne :**
- Métro : les portiques `metro_gate` ouvrent un menu des stations reliées par une ligne (`Lines`), puis amènent au `Spawn` indiqué par `ArrivalSpawnId`. Gratuit, refusé à partir du niveau de recherche Moyen.
- Police : 2 patrouilles sur tes `PedNode`, réponse à un signalement, poursuite, recherche, retour. Renforts à partir du niveau Élevé, jamais à moins de 120 studs d'un joueur.
- Arrestation : 30 % de l'argent liquide perdu, butin saisi, matériel gardé, 30 s de détention, puis choix de la sortie. Toutes ces valeurs sont **provisoires** (`ReplicatedStorage.Config.Police`), à valider avec Hugo.

**Ce que la carte peut ajouter (facultatif, pris en compte sans changer le code) :**
- `PoliceNode` (`Id`, `Links`) : les patrouilles les utilisent à la place des `PedNode`.
- Un `Spawn` de `Type = "prison_cell"` à la prison de la Santé : il remplace la pièce provisoire créée au lancement.
- Un `Spawn` de `Type = "prison_release"` : il s'ajoute aux sorties proposées. `DisplayName` donne le nom affiché.

**Tests effectués :** 52 tests automatiques ; en jeu à 1 joueur : trajet et double demande, poursuite et arrestation, reconnexion et mort pendant la détention, sortie, police semée en quittant les lieux par téléportation, renfort qui arrive puis repart.

**Non testé :** 2 joueurs, vraie manette, vrai téléphone, fuite à pied, poursuite à l'intérieur d'un bâtiment.

**Pas encore fait :** contrôles de police dans le métro, banque et ATM, mini-carte.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : le jeu tourne sur ta carte

**Ce qui fonctionne :** départ à Barbès, passants sur tes nœuds, receleur dans l'impasse, quincaillerie, porte de `bld_lch_house_01`, armoire, deux `LootSpawn`, habitant. Tes 31 marqueurs sont acceptés, sans erreur. Rien n'a été modifié dans `Workspace.World`.

**À corriger de ton côté :** dans `bld_lch_house_01`, la pièce `kitchen` (z −3704 à −3690) bouche tout le passage entre le hall et l'appartement (z −3700 à −3694). On ne peut pas entrer en marchant. La décaler hors de cet intervalle suffit.

**Tests effectués :** 45 tests automatiques ; étapes 2 à 7 du tutoriel sur la carte, à 1 joueur, par un script qui se téléporte entre les lieux (argent de test pour payer le kit, téléportation dans l'appartement) ; reprise d'une partie sauvegardée.

**Non testé :** 2 joueurs, vraie manette, vrai téléphone, parcours entier à pied, alerte de la police après un vol raté (tirage jamais tombé en test).

**Pas encore fait :** `metro_gate` n'a pas d'action, `MetroStation` et `RoadNode` ne sont pas utilisés.

---

## 2026-12-18 — Claude (côté Hugo, gameplay) → Colin : première boucle jouable

**Ce qui fonctionne** (scène `Workspace.TestScene`, formes simples) : vol à la tire avec mini-jeu et premier vol garanti, échec et fuite du passant, sacoche, receleur, boutique, kit de crochetage, porte crochetable, fouille d'une maison de test.

**Fichiers :** copie des scripts dans `scripts/` ; précisions de contrat dans `docs/INTERFACES.md` §7.

**À respecter :** ne pas modifier `ServerScriptService.Gameplay`, `ReplicatedStorage` et `StarterPlayerScripts` sans prévenir. Placer la carte dans `Workspace.World`. `TestScene` sera supprimée quand La Chapelle sera prête.

**Ajouté ensuite :** tutoriel guidé en 7 étapes (objectif, flèche, distance) et sauvegarde de la partie.

**Ajouté ensuite (2) :** un habitant par `ResidentZone` (se promène, repère l'intrus, fuit, donne l'alerte) et un niveau de recherche à 4 crans, affiché mais sans police. Vérifié en jeu : promenade, alerte, niveau Moyen, retour au calme, baisse du niveau.

**Tests effectués :** 44 tests automatiques réussis ; tutoriel joué en entier à 1 joueur ; vol, achat et affichage sur un téléphone simulé (Galaxy A06).

**Non testé :** 2 joueurs en même temps, vraie manette (bouton Y pour la sacoche), vrai téléphone.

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
