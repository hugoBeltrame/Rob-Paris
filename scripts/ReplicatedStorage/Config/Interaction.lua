--!strict
-- Réglages des invites d'interaction. Les textes peuvent être remplacés sur un
-- marqueur avec les attributs ActionText et ObjectText.
return {
	MaxDistance = 9, -- studs
	DistanceTolerance = 4, -- marge serveur pour la latence
	PlayerCooldown = 0.3, -- secondes entre deux interactions d'un joueur
	KeyboardKey = Enum.KeyCode.E,
	GamepadKey = Enum.KeyCode.ButtonX,
	Types = {
		loot_container = { action = "Fouiller", object = "Caisse" },
		loot_item = { action = "Prendre", object = "Objet" },
		pickpocket = { action = "Voler", object = "Passant" },
		fence = { action = "Vendre", object = "Receleur" },
		vendor = { action = "Acheter", object = "Boutique" },
		window = { action = "Casser", object = "Fenêtre", hold = 1.2 }, -- plus rapide qu'une serrure, mais bruyant
		door = { action = "Crocheter", object = "Porte" },
		metro_gate = { action = "Prendre", object = "Métro" },
		prison_exit = { action = "Sortir", object = "Cellule" },
		cash_register = { action = "Parler", object = "Caissier" },
		atm = { action = "Utiliser", object = "Distributeur" },
		test_cash = { action = "Prendre", object = "Argent de test" },
	} :: { [string]: { action: string, object: string, hold: number? } },
}
