--!strict
-- Tables de butin : poids relatifs, pas des pourcentages.
export type LootEntry = { itemId: string, weight: number }

local LootTables: { [string]: { LootEntry } } = {
	passerby_modest = {
		{ itemId = "wallet", weight = 5 },
		{ itemId = "phone", weight = 3 },
		{ itemId = "watch", weight = 1 },
	},
	passerby_wealthy = {
		{ itemId = "phone", weight = 3 },
		{ itemId = "watch", weight = 3 },
		{ itemId = "jewel", weight = 2 },
	},
	test_common = {
		{ itemId = "wallet", weight = 5 },
		{ itemId = "phone", weight = 3 },
		{ itemId = "watch", weight = 1 },
	},
	test_house = {
		{ itemId = "ornament", weight = 4 },
		{ itemId = "small_electronics", weight = 3 },
		{ itemId = "jewel", weight = 1 },
	},
}

return LootTables
