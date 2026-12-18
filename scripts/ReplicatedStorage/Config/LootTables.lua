--!strict
-- Tables de butin : poids relatifs, pas des pourcentages.
export type LootEntry = { itemId: string, weight: number }

local LootTables: { [string]: { LootEntry } } = {
	passerby_modest = {
		{ itemId = "wallet", weight = 5 },
		{ itemId = "phone", weight = 3 },
		{ itemId = "watch", weight = 1 },
	},
	passerby_student = {
		{ itemId = "phone", weight = 4 },
		{ itemId = "wallet", weight = 5 },
		{ itemId = "small_electronics", weight = 1 },
	},
	passerby_tourist = {
		{ itemId = "wallet", weight = 3 },
		{ itemId = "phone", weight = 4 },
		{ itemId = "watch", weight = 3 },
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
	lch_house_modest = {
		{ itemId = "wallet", weight = 3 },
		{ itemId = "phone", weight = 3 },
		{ itemId = "ornament", weight = 3 },
		{ itemId = "small_electronics", weight = 2 },
		{ itemId = "jewel", weight = 1 },
	},
	-- Meuble sans attribut LootTable.
	default_container = {
		{ itemId = "wallet", weight = 4 },
		{ itemId = "ornament", weight = 4 },
		{ itemId = "watch", weight = 2 },
	},
	test_house = {
		{ itemId = "ornament", weight = 4 },
		{ itemId = "small_electronics", weight = 3 },
		{ itemId = "jewel", weight = 1 },
	},
}

return LootTables
