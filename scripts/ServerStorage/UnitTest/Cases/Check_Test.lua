return function(t)
	local Domain = game.ServerScriptService.Gameplay.Domain
	local StationCheck, PlayerState = require(Domain.StationCheck), require(Domain.PlayerState)
	local Items = { ring = { name = "Bague", category = "stolen", value = 10, size = 1 } }
	local config = { CheckChance = 0.35, CheckCooldownSeconds = 180 }
	local expect = t.expect
	local function decide(changes)
		local context = { hasGuard = true, wanted = false, now = 1000, roll = 0.1 }
		for key, value in changes do
			context[key] = value
		end
		return StationCheck(context, config)
	end
	t.test("contrôle : policier présent, hasard et délai", function()
		expect.equal(decide({}), true)
		expect.equal(decide({ roll = 0.35 }), false)
		expect.equal(decide({ hasGuard = false }), false)
		expect.equal(decide({ wanted = true }), false)
		expect.equal(decide({ lastCheck = 900 }), false)
		expect.equal(decide({ lastCheck = 820 }), true)
	end)
	t.test("contrôle accepté : butin saisi, amende limitée à l'argent liquide", function()
		local state = PlayerState.new(Items, { capacity = 3, cash = 20 })
		state:addItem("ring", "a")
		state:addItem("ring", "b")
		local seized, paid = state:confiscate(30)
		expect.equal(seized, 2)
		expect.equal(paid, 20)
		expect.equal(state:getCash(), 0)
		expect.equal(state:getUsedSpace(), 0)
	end)
	t.test("contrôle accepté sans butin : rien ne change", function()
		local state = PlayerState.new(Items, { capacity = 3, cash = 20 })
		local seized, paid = state:confiscate(30)
		expect.equal(seized + paid, 0)
		expect.equal(state:getCash(), 20)
	end)
end
