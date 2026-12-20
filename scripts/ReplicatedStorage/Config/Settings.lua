--!strict
-- Réglages du joueur : aide aux mini-jeux et touches du clavier.
-- actions : chemins dans ReplicatedStorage.Inputs. Les noms de touches sont ceux d'Enum.KeyCode.
export type Key = { id: string, label: string, default: string, actions: { { string } } }

return {
	-- Aide aux mini-jeux : curseur plus lent, zone plus large. Les gains ne changent pas.
	AssistSpeed = 0.7,
	AssistWidth = 1.4,
	AssistMaxWidth = 0.5,
	Keys = {
		{ id = "interact", label = "Interagir et mini-jeux", default = "E", actions = { { "MinigameContext", "Press" } } },
		{ id = "close", label = "Fermer ou annuler", default = "Q", actions = { { "MinigameContext", "Cancel" }, { "MenuContext", "Close" } } },
		{ id = "satchel", label = "Sacoche", default = "B", actions = { { "PlayContext", "ToggleSatchel" } } },
		{ id = "map", label = "Grande carte", default = "G", actions = { { "PlayContext", "ToggleMap" } } },
		{ id = "settings", label = "Réglages", default = "O", actions = { { "PlayContext", "ToggleSettings" } } },
		{ id = "aim", label = "Viser", default = "F", actions = { { "WeaponContext", "Aim" } } },
		{ id = "fire", label = "Tirer à blanc", default = "R", actions = { { "WeaponContext", "Fire" } } },
	} :: { Key },
	-- Touches de déplacement (position physique : ZQSD sur un clavier français).
	Reserved = { W = true, A = true, S = true, D = true, I = true } :: { [string]: boolean },
}
