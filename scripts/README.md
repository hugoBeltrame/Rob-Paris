# Copie des scripts

Le jeu vit dans la place Team Create (DECISIONS.md, D7). Ce dossier est une **copie texte** pour l'historique et la relecture : modifier un fichier ici ne change pas le jeu.

- Le chemin du fichier est le chemin dans Studio : `ServerScriptService/Gameplay/Main.server.lua` → `ServerScriptService.Gameplay.Main`.
- `.server.lua` = Script, `.client.lua` = LocalScript, `.lua` = ModuleScript.
- Non copiés : `ReplicatedStorage.Remotes`, `ReplicatedStorage.Inputs` (touches) et `Workspace.TestScene`.

Tests : lancer Play, puis exécuter côté serveur `require(game.ServerStorage.UnitTest.RunUnitTest)()`.
