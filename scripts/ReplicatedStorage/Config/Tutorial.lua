--!strict
-- Étapes du tutoriel, dans l'ordre. Une étape se termine par un événement (event)
-- ou par un état du joueur (goal). target : type d'interaction montré par la flèche.
export type Step = {
	id: string, text: string, target: string,
	event: string?, goal: ("kit_price" | "kit_owned")?, inBuilding: boolean?,
}

return {
	{ id = "steal", text = "Approche-toi derrière un passant et vole-le.", target = "pickpocket", event = "TheftSucceeded" },
	{ id = "sell", text = "Va vendre ton butin au receleur.", target = "fence", event = "SaleCompleted" },
	{ id = "earn", text = "Vole et revends pour payer un kit de crochetage.", target = "pickpocket", goal = "kit_price" },
	{ id = "buy", text = "Achète le kit de crochetage à la boutique.", target = "vendor", goal = "kit_owned" },
	{ id = "open", text = "Crochète la porte de la maison.", target = "door", event = "DoorUnlocked" },
	{ id = "loot", text = "Fouille la maison et prends un objet.", target = "loot_container", event = "LootCollected", inBuilding = true },
	{ id = "resell", text = "Sors et revends ton butin au receleur.", target = "fence", event = "SaleCompleted" },
} :: { Step }
