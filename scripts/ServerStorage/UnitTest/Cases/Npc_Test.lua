return function(t)
	local Config = game.ReplicatedStorage.Config
	local Npcs, Loot, Games = require(Config.Npcs), require(Config.LootTables), require(Config.Minigames)
	local Items, Balance = require(Config.Items), require(Config.Balance)
	local expect = t.expect
	local function average(id)
		local total, weight = 0, 0
		for _, entry in Loot[id] do
			total += Items[entry.itemId].value * entry.weight
			weight += entry.weight
		end
		return total / weight
	end
	t.test("chaque profil de passant a un butin et une difficulté valides", function()
		for id, profile in Npcs do
			expect.equal(Loot[profile.lootTable] ~= nil, true)
			expect.equal(Games[profile.difficulty] ~= nil, true)
			expect.equal(profile.cooldownSeconds > 0 and profile.reportChance <= 1, true)
		end
		for _, id in Balance.AutoPasserbyProfiles do
			expect.equal(Npcs[id] ~= nil, true)
		end
	end)
	t.test("un butin plus riche va avec un vol plus difficile", function()
		expect.equal(average("passerby_modest") < average("passerby_tourist"), true)
		expect.equal(average("passerby_tourist") < average("passerby_wealthy"), true)
		expect.equal(Games.PickpocketEasy.width > Games.PickpocketMedium.width, true)
		expect.equal(Games.PickpocketMedium.width > Games.PickpocketHard.width, true)
	end)
end
