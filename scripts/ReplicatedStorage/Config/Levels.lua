--!strict
-- Expérience et niveaux. Valeurs de départ, à équilibrer. Le niveau est distinct de l'argent.
return {
	XpPerLevel = 50, -- passer du niveau n au niveau n+1 demande n fois cette valeur
	MaxLevel = 30,
	-- Avantage : zone de réussite des mini-jeux un peu plus large à chaque niveau.
	ZoneBonusPerLevel = 0.02,
	ZoneBonusMax = 0.2,
	Rewards = {
		TheftSucceeded = 10,
		DoorPicked = 20,
		LootCollected = 8,
		StoreRobbed = 40,
		TutorialCompleted = 50,
	},
}
