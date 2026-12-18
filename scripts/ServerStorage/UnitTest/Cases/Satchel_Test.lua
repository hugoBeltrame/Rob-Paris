return function(t)
	local PlayerState = require(game.ServerScriptService.Gameplay.Domain.PlayerState)
	local Items = { ring = { name = "Bague", category = "stolen", value = 10, size = 2 } }
	local expect = t.expect
	t.test("jeter : un seul objet, une seule fois, sans gain", function()
		local state = PlayerState.new(Items, { capacity = 4, cash = 5 })
		state:addItem("ring", "a")
		state:addItem("ring", "b")
		local uid = state:snapshot().items[1].uid
		expect.equal(state:removeItem(uid), "ring")
		expect.equal(state:removeItem(uid), nil)
		expect.equal(state:getUsedSpace(), 2)
		expect.equal(state:getCash(), 5)
		expect.equal(state:canHold("ring"), true)
	end)
	t.test("jeter : un identifiant inconnu ne change rien", function()
		local state = PlayerState.new(Items, { capacity = 4, cash = 5 })
		state:addItem("ring", "a")
		expect.equal(state:removeItem(999), nil)
		expect.equal(state:removeItem(0 / 0), nil)
		expect.equal(state:getUsedSpace(), 2)
	end)
end
