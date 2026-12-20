--!strict
-- Valeurs de départ provisoires, à valider par Hugo et Colin.
return {
	StartingCash = 0,
	SatchelCapacity = 6,
	LootContainerRefillSeconds = 120,
	TestCashAmount = 50,
	FleeSeconds = 6,
	PasserbyPauseChance = 0.25, -- à chaque nœud atteint
	PasserbyPauseSeconds = NumberRange.new(2, 6),
	TheftWitnessDistance = 25, -- studs : les passants proches d'un vol raté se retournent
	TheftWitnessFleeDistance = 12, -- plus près, ils s'enfuient
	AutoPasserbyEveryNodes = 2, -- réseaux piétons sans NpcSpawn de passant
	AutoPasserbyProfiles = { "passerby_modest", "passerby_student", "passerby_tourist", "passerby_wealthy" }, -- à tour de rôle
	DoorRelockSeconds = 120,
	WindowRepairSeconds = 120,
	WindowHeardChance = 0.7, -- un habitant de la maison entend la vitre et appelle la police
}
