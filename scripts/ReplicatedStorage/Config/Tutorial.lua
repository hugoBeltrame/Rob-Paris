--!strict
-- Étapes du tutoriel, dans l'ordre. Une étape se termine par un événement (event)
-- ou par un état du joueur (goal). target : type d'interaction montré par la flèche.
-- {action} est remplacé à l'écran par la commande de l'appareil (clavier, manette, tactile).
-- tip : conseil affiché une fois, au début de l'étape.
export type Tip = { title: string, detail: string }
export type Step = {
	id: string, text: string, target: string,
	event: string?, goal: ("kit_price" | "kit_owned")?, inBuilding: boolean?,
	skippable: boolean?, -- la réussite de l'étape suivante suffit
	tip: Tip?,
}

local steps: { Step } = {
	{
		id = "steal", text = "Approche-toi derrière un passant et {action}.", target = "pickpocket", event = "TheftSucceeded",
		tip = { title = "Bienvenue à Paris", detail = "Gagne de l'argent, progresse et évite la police." },
	},
	{
		id = "sell", text = "Va vendre ton butin au receleur.", target = "fence", event = "SaleCompleted",
		tip = { title = "Premier butin !", detail = "Il est dans ta sacoche. Vends-le pour avoir de l'argent liquide." },
	},
	{
		id = "earn", text = "Vole et revends pour payer un kit de crochetage.", target = "pickpocket", goal = "kit_price",
		tip = { title = "À toi de jouer", detail = "Maintenant, un vol peut rater et le passant peut appeler la police." },
	},
	{ id = "buy", text = "Achète le kit de crochetage à la boutique.", target = "vendor", goal = "kit_owned" },
	{
		id = "open", text = "Va à la maison et crochète la porte.", target = "door", event = "DoorUnlocked", skippable = true,
		tip = { title = "Kit de crochetage", detail = "Appuie quand le curseur passe dans la zone large." },
	},
	{
		id = "loot", text = "Fouille la maison et prends un objet.", target = "loot_container", event = "LootCollected", inBuilding = true,
		tip = { title = "Sois discret", detail = "Si un habitant te voit trop longtemps, il appelle la police." },
	},
	{ id = "resell", text = "Sors et revends ton butin au receleur.", target = "fence", event = "SaleCompleted" },
}

return {
	Steps = steps,
	-- Objectifs de secours, quand le joueur a perdu son butin ou son argent.
	EmptySatchel = "Ta sacoche est vide : vole d'abord un passant.",
	SellForKit = "Va vendre ton butin pour payer le kit.",
	FullSatchel = "Ta sacoche est pleine : vends ton butin avant de fouiller.",
	Jailed = "Purge ta peine, puis choisis où sortir.",
	EndText = "Tutoriel terminé ! La ville est à toi.",
	EndTips = {
		{ title = "Tutoriel terminé !", detail = "Vole, cambriole et achète une plus grande sacoche." },
		{ title = "La grande carte", detail = "Ouvre-la depuis la mini-carte pour choisir où aller." },
		{ title = "Les quartiers", detail = "Chacun a un niveau conseillé. Tu peux entrer partout, mais c'est plus risqué." },
		{ title = "Besoin d'aide ?", detail = "Les commandes et les conseils sont dans les réglages." },
	} :: { Tip },
}
