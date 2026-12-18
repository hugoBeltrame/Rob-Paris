--!strict
-- Règles du métro. Valeurs provisoires : gratuit et sans découverte préalable (question 17).
return {
	MaxWantedLevel = 1, -- au-dessus, le métro est refusé
	CooldownSeconds = 3,
	StreamTimeoutSeconds = 5, -- attente maximale du décor d'arrivée
}
