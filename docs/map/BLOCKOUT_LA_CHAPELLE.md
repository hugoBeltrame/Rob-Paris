# Blockout — Barbès-Rochechouart / boulevard de la Chapelle (v1)

> Responsable : Colin. Statut : **blockout à valider** par Colin, puis par Hugo pour les points d'intégration.
> Place : rob-paris (placeId 125506677599466), version 9 de l'historique. Version 8 = avant le blockout.

## Contenu (Workspace/World, environ 1 700 Parts)

- Carrefour Barbès-Rochechouart : bd de la Chapelle (est), bd de Rochechouart (ouest), bd de Barbès (nord), bd de Magenta (sud-sud-est), rue de la Goutte-d'Or et deux rues transversales.
- Ligne 2 aérienne : rampe vers le tunnel à l'ouest, viaduc au-dessus des voies de la gare du Nord.
- Stations Barbès-Rochechouart et La Chapelle (environ 1 300 studs à l'est).
- 142 immeubles fermés (5 à 7 étages), hôpital Lariboisière en volume fermé.
- `bld_lch_house_01` : porte animable, hall, appartement au rez-de-chaussée. Étages fermés.
- `bld_lch_toolshop_01` : quincaillerie avec comptoir du vendeur.
- `passage_lch_receleur` : impasse au nord du boulevard, receleur au fond.
- Quartier centré sur (3000, 0, -3600), nord = −Z. TestScene, SpawnLocation, ReplicatedStorage et scripts de Hugo non modifiés.

## Identifiants

| Tag | Id |
|---|---|
| District | `district_la_chapelle` |
| Spawn | `spawn_lch_initial` (trottoir nord devant Barbès), `spawn_lch_la_chapelle_arrival`, `spawn_lch_house_01_exit` |
| Interaction | `int_lch_house_01_front_door` (door), `int_lch_house_01_wardrobe` (loot_container), `int_lch_toolshop_vendor` (vendor), `int_lch_fence_01` (fence), `int_lch_barbes_gate_n/_s`, `int_lch_la_chapelle_gate_n/_s` (metro_gate) |
| Door | `door_lch_house_01_front` (PrimaryPart = Panel, charnière à gauche) |
| LootSpawn | `loot_lch_house_01_a`, `loot_lch_house_01_b` (LootTable `lch_house_modest`) |
| NpcSpawn | `npc_lch_toolshop_vendor`, `npc_lch_fence_01` |
| MetroStation | `metro_barbes_rochechouart` (lignes 2, 4), `metro_la_chapelle` (ligne 2) |
| Navigation | 11 `PedNode`, 13 `RoadNode`, aucun doublon ni lien cassé |

## Ajouts hors INTERFACES.md v0 (à valider avec Hugo)

- Spawn `Type = "respawn"` pour l'arrivée à La Chapelle.
- Attribut `StationId` sur les portiques `metro_gate`.
- Attribut `ShopKind = "tools"` sur la quincaillerie.

## Tests

Contrôle des identifiants (doublons, liens) fait dans Studio. Pas encore testé en jeu (marche, collisions, entrée/sortie de la maison).

## Suite proposée

Blockout de la prison de la Santé, puis schéma routier complet. Blender pour les arches du viaduc et les façades.
