return function(t)
	local Config = require(game.ReplicatedStorage.Config.Ai)
	local AiLevel = require(game.ServerScriptService.Gameplay.Domain.AiLevel)
	local expect = t.expect
	t.test("niveau de détail selon la distance", function()
		expect.equal(AiLevel(0, Config), "near")
		expect.equal(AiLevel(Config.NearDistance, Config), "near")
		expect.equal(AiLevel(Config.FarDistance, Config), "mid")
		expect.equal(AiLevel(Config.FarDistance + 1, Config), "far")
		expect.equal(AiLevel(math.huge, Config), "far")
	end)
end
