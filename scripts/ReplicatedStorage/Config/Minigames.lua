--!strict
-- Difficulté des mini-jeux. speed : tours (ou traversées) par seconde.
-- width : largeur de la zone de réussite, en fraction du parcours.
export type Difficulty = {
	kind: string, label: string, speed: number, width: number,
	segments: number, maxMisses: number, seconds: number,
}

return {
	PickpocketEasy = { kind = "circle", label = "Voler", speed = 0.6, width = 0.2, segments = 1, maxMisses = 0, seconds = 6 },
	PickpocketMedium = { kind = "circle", label = "Voler", speed = 0.75, width = 0.16, segments = 1, maxMisses = 0, seconds = 6 },
	PickpocketHard = { kind = "circle", label = "Voler", speed = 0.9, width = 0.12, segments = 1, maxMisses = 0, seconds = 5 },
	-- Serrures par LockTier. Un échec ne détruit pas le kit (règle à valider).
	Locks = {
		{ kind = "bar", label = "Crocheter", speed = 0.7, width = 0.24, segments = 3, maxMisses = 2, seconds = 20 },
		{ kind = "bar", label = "Crocheter", speed = 1, width = 0.16, segments = 4, maxMisses = 2, seconds = 20 },
	} :: { Difficulty },
}
