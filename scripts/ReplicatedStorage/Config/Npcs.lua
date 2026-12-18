--!strict
-- Profils des passants, référencés par l'attribut Profile des marqueurs NpcSpawn.
-- name : affiché sur l'invite, pour reconnaître le profil sans se fier aux couleurs.
-- reportChance : probabilité d'appeler la police après un vol raté.
-- cooldownSeconds : délai avant de pouvoir revoler la même personne.
export type Profile = {
	name: string, lootTable: string, difficulty: string, walkSpeed: number, reportChance: number,
	cooldownSeconds: number, shirt: Color3, trousers: Color3,
}

return {
	passerby_modest = {
		name = "Passant", lootTable = "passerby_modest", difficulty = "PickpocketEasy", walkSpeed = 7,
		reportChance = 0.15, cooldownSeconds = 30,
		shirt = Color3.fromRGB(70, 95, 130), trousers = Color3.fromRGB(50, 50, 60),
	},
	passerby_student = {
		name = "Étudiant", lootTable = "passerby_student", difficulty = "PickpocketEasy", walkSpeed = 10,
		reportChance = 0.1, cooldownSeconds = 30,
		shirt = Color3.fromRGB(85, 130, 80), trousers = Color3.fromRGB(60, 80, 120),
	},
	passerby_tourist = {
		name = "Touriste", lootTable = "passerby_tourist", difficulty = "PickpocketMedium", walkSpeed = 5,
		reportChance = 0.25, cooldownSeconds = 45,
		shirt = Color3.fromRGB(225, 165, 70), trousers = Color3.fromRGB(190, 175, 145),
	},
	passerby_wealthy = {
		name = "Passant aisé", lootTable = "passerby_wealthy", difficulty = "PickpocketHard", walkSpeed = 9,
		reportChance = 0.4, cooldownSeconds = 60,
		shirt = Color3.fromRGB(120, 55, 65), trousers = Color3.fromRGB(35, 35, 40),
	},
} :: { [string]: Profile }
