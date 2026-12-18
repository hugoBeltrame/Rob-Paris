--!strict
-- Règles du métro : payant, fraude possible (décision D10). Les valeurs restent à équilibrer.
return {
	Fare = 10,
	MaxWantedLevel = 1, -- au-dessus, le métro est refusé
	CooldownSeconds = 3,
	StreamTimeoutSeconds = 5, -- attente maximale du décor d'arrivée
}
