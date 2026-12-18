--!strict
-- Niveau de recherche. Valeurs provisoires.
return {
	Names = { "Faible", "Moyen", "Élevé", "Critique" },
	DecaySeconds = 45, -- sans nouveau délit, le niveau baisse d'un cran
	Crimes = { pickpocket = 1, burglary = 2, metro_fraud = 1, check_refused = 1, robbery = 2, robbery_long = 3, shot = 3 } :: { [string]: number },
}
