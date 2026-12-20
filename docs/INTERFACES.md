# Contrats carte ↔ gameplay — brouillon v0

> Statut : **proposition**, à valider par Hugo et Colin avant implémentation (CLAUDE.md §2.4).
> Principe : la carte (Colin) place des **marqueurs nommés avec des attributs Roblox**. Le gameplay (Hugo) les découvre au démarrage du serveur via des dossiers et des tags `CollectionService`. Le gameplay ne dépend jamais de la géométrie interne d'un bâtiment, et la carte ne contient aucun script de gameplay.

## 1. Conventions générales

| Sujet | Convention |
|---|---|
| Unité | 1 stud Roblox. Échelle de référence : 1 stud ≈ 0,28 m (personnage R15 ≈ 5,5 studs). **À valider** |
| Axes | Y vers le haut. Le nord de Paris correspond à −Z (à confirmer sur le plan) |
| Identifiants | `snake_case` ASCII, stables, préfixés par leur type : `district_la_chapelle`, `bld_lch_house_01`, `int_lch_house_01_front_door` |
| Marqueurs | `Part` invisible, ancrée, `CanCollide=false`, `CanQuery=false`, `Transparency=1`. Le **devant** du marqueur (LookVector) indique la direction dans laquelle le joueur ou le PNJ fait face |
| Données | Attributs Roblox sur le marqueur (`Id`, `Type`, …), jamais encodées seulement dans le nom |
| Tags | Un tag `CollectionService` par type de marqueur (liste ci-dessous) |
| Validation | Au démarrage, un script serveur vérifie les ID manquants, les doublons et les références cassées, puis affiche une erreur claire dans la sortie |

## 2. Arborescence proposée dans le Workspace

```
Workspace
└── World                      (propriété de Colin)
    ├── Districts/<DistrictId>/
    │   ├── Geometry/          (rues, façades, décor : libre pour Colin)
    │   ├── Bounds/            (volumes du quartier)
    │   ├── Buildings/<BuildingId>/
    │   │   ├── Exterior/
    │   │   ├── Interior/      (peut être chargé à la demande plus tard)
    │   │   └── Markers/       (interactions, butin, habitants)
    │   ├── Markers/           (spawns, vendeurs, ATM, PNJ, police)
    │   └── Navigation/        (nœuds piétons, véhicules, police)
    └── Metro/<StationId>/
```

## 3. Types de marqueurs

| Tag | Attributs obligatoires | Attributs optionnels | Usage |
|---|---|---|---|
| `District` (sur un volume dans `Bounds/`) | `Id`, `DisplayName`, `RecommendedLevel` | `Priority` (chevauchements) | Message de quartier, difficulté |
| `Building` (sur le Model) | `Id`, `Type` (`house_modest`, `house_rich`, `shop`, `convenience_store`, …), `DistrictId` | `InteriorId` | Cambriolage, entrée et sortie |
| `Interaction` | `Id`, `Type` (`door`, `window`, `vendor`, `fence`, `atm`, `loot_container`, `metro_gate`, `cash_register`), `BuildingId` ou `DistrictId` | `LockTier`, `LootTable` (conteneurs), `StationId` (obligatoire pour `metro_gate`), `ActionText`, `ObjectText`, `IgnoreLineOfSight` | Point où apparaît l'invite « E » |
| `Door` (sur le Model de porte) | `Id`, `InteractionId` | `HingeSide` (`Left` par défaut, ou `Right`) | Le gameplay anime l'état de la porte (verrouillée, ouverte, fermée) ; Colin fournit un `PrimaryPart` et une charnière |
| `Window` (sur la vitre, un `BasePart`) | `Id`, `InteractionId` | — | Vitre à casser. Le gameplay la rend invisible et traversable, puis la remet |
| `Spawn` | `Id`, `Type` (`initial`, `prison_arrival`, `prison_release`, `respawn`, `interior_exit`) | `DistrictId`, `DisplayName` (nom affiché) | Apparition, sortie de prison, reprise |
| `LootSpawn` | `Id`, `BuildingId`, `LootTable` | `Size` | Objets à voler dans un intérieur ; le jeu pose une forme provisoire sur la surface sous le marqueur |
| `NpcSpawn` | `Id`, `Profile` | `NodeId` (un `PedNode`, obligatoire pour un passant) | Passants (`passerby_modest`, `passerby_student`, `passerby_tourist`, `passerby_wealthy`) et vendeurs immobiles (`fence`, `vendor_tools`, `cashier`) |
| `ResidentZone` | `Id`, `Profile` | `BuildingId` | Zone où se promène un habitant ; tout joueur dedans est un intrus. Base de la zone au niveau du sol. Profil : `resident_modest` |
| `PedNode`, `PoliceNode` | `Id`, `Links` (liste d'Id séparés par des virgules) | — | Graphe de navigation des IA |
| `VehicleNode` | `Id`, `Links`, `SpeedLimit` | — | Circulation |
| `RoadNode` | `Id`, `Links`, `RoadName` | — | GPS et mini-carte |
| `MetroStation` | `Id` (liste dans `Config/MetroLines`), `DisplayName`, `Lines` (`"2,12"`), `ArrivalSpawnId` | — | Téléportation en métro |
| `AnimAnchor` | `Id`, `ForInteractionId` | — | Position et orientation exactes du joueur pendant l'animation |

## 4. Données du côté gameplay (propriété de Hugo)

ModuleScripts Luau centralisés dans `ReplicatedStorage/Config/` (copie texte dans `scripts/`) : objets, tables de butin, prix, niveaux des quartiers, difficulté des mini-jeux, police. La carte n'y écrit pas. Elle référence seulement les ID (`LootTable = "lch_house_modest"`).

## 5. Événements de jeu (serveur)

`TheftSucceeded`, `TheftFailed`, `LootCollected`, `SaleCompleted`, `PurchaseCompleted`, `DoorUnlocked`, `DistrictChanged`, `WantedChanged`, `ArrestCompleted`, `MetroTravelCompleted`, `TutorialStepCompleted`.
Chaque événement porte un identifiant de transaction unique, pour qu'aucune récompense ni pénalité ne soit appliquée deux fois.

## 6. Questions ouvertes pour Colin

1. L'échelle de 1 stud ≈ 0,28 m te convient-elle ?
2. Préfères-tu les attributs Roblox (proposé) ou des données séparées (table Luau qui pointe vers des positions) ?
3. Les intérieurs : sont-ils dans le même Workspace (sous le bâtiment) ou dans une zone à part, avec une téléportation à l'entrée ?
4. Un dossier par quartier dans Team Create te convient-il pour éviter les conflits ?

## 7. Précisions issues du prototype (2026-12-18)

Utilisé dans `Workspace.TestScene`, à valider par Colin comme le reste :

- **Porte :** le marqueur est devant la porte, côté extérieur, et son LookVector pointe vers l'intérieur. Depuis l'intérieur, on peut toujours sortir. L'invite reste visible des deux côtés sans attribut supplémentaire.
- **Vendeurs (`fence`, `vendor`) :** le marqueur est posé au sol, là où se tient le joueur. Le PNJ apparaît 3 studs devant et regarde le joueur, sauf si un `NpcSpawn` de vendeur est à moins de 20 studs : il se tient alors à cet endroit.
- **Supérette :** un `Building` de type `convenience_store`, avec une `Interaction` de type `cash_register` (attribut `BuildingId`) posée côté client du comptoir, LookVector vers le caissier. Derrière le comptoir, un `NpcSpawn` de profil `cashier` à moins de 20 studs, tourné vers le client. Sans lui, le caissier apparaît 3 studs devant le marqueur. Le joueur vise le caissier à 16 studs au plus : rien de solide entre eux plus haut que le comptoir, et une sortie dégagée.
- **Fenêtre :** une `Interaction` de type `window` (attribut `BuildingId`), posée dehors devant la vitre. L’ouverture fait au moins 4 studs de large et 6 de haut, avec un rebord de 1 stud environ. Rien derrière la vitre.
- **Conteneurs :** le marqueur est devant le meuble, pas dedans.
- Tags vérifiés au démarrage : `District`, `Building`, `Interaction`, `Door`, `Spawn`, `LootSpawn`, `PedNode`, `NpcSpawn`. Les erreurs s'affichent dans la sortie avec le préfixe `[Carte]`.
- **Conteneur sans `LootTable` :** butin par défaut (`default_container`).
- **Passants automatiques :** un réseau de `PedNode` sans `NpcSpawn` de passant en reçoit un tous les 2 nœuds.
- **Départ :** les joueurs apparaissent sur le `Spawn` de type `initial`. Pour démarrer dans la scène de test, mettre l'attribut `StartHere` à `true` sur `Workspace.TestScene`.
- **Police :** patrouille sur les `PoliceNode`, ou sur les `PedNode` de `Workspace.World` s'il n'y en a pas.
- **Prison :** les détenus vont sur le `Spawn` de type `prison_arrival`, ou dans une pièce provisoire s'il n'existe pas.
- **Mini-carte :** tracée à partir des liens entre `RoadNode` et entre `PedNode`, en ligne droite. Un `PedNode` est relié à la rue la plus proche, à 80 studs au plus. Le texte entre parenthèses d'un `RoadName` n'est pas affiché.
- **Contrôles du métro :** le policier se tient à 8 studs du `metro_gate`, dans le sens de son LookVector. Cet endroit doit être dégagé et accessible à pied.
- **Quartiers :** détectés en plan (X, Z) à partir de la position et de la taille du volume `District`. Le volume doit rester aligné sur les axes ; si deux se chevauchent, le plus grand `Priority` l'emporte.
