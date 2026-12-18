--!strict
-- Profils des passants, référencés par l'attribut Profile des marqueurs NpcSpawn.
return {
	passerby_modest = {
		lootTable = "passerby_modest", difficulty = "PickpocketEasy", walkSpeed = 7, reportChance = 0.15,
		shirt = Color3.fromRGB(70, 95, 130), trousers = Color3.fromRGB(50, 50, 60),
	},
	passerby_wealthy = {
		lootTable = "passerby_wealthy", difficulty = "PickpocketHard", walkSpeed = 9, reportChance = 0.4,
		shirt = Color3.fromRGB(120, 55, 65), trousers = Color3.fromRGB(35, 35, 40),
	},
} :: { [string]: { lootTable: string, difficulty: string, walkSpeed: number, reportChance: number, shirt: Color3, trousers: Color3 } }
