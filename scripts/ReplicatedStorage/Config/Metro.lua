--!strict
-- Règles du métro : payant, fraude possible (décision D10). Les valeurs restent à équilibrer.
return {
	Fare = 10,
	MaxWantedLevel = 1, -- au-dessus, le métro est refusé
	CooldownSeconds = 3,
	-- Contrôle par le policier posté près du portique
	CheckChance = 0.35,
	CheckCooldownSeconds = 180, -- par joueur, pour éviter le harcèlement
	CheckSeconds = 20, -- temps pour répondre ; ensuite, c'est un refus
	CheckFine = 30, -- si du butin est trouvé ; jamais plus que l'argent liquide
	StreamTimeoutSeconds = 5, -- attente maximale du décor d'arrivée
}
